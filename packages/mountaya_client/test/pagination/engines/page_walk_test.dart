import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

const _list = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'listThings',
  method: 'GET',
  path: '/v1/things',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

/// The pages of a listing of four things, by the cursor each is asked for with.
const Map<String?, ({List<String> rows, String? next})> _pages = {
  null: (rows: ['a', 'b'], next: 'c2'),
  'c2': (rows: ['c'], next: 'c3'),
  'c3': (rows: ['d'], next: null),
};

String _name(Object? json) => (json as Map<String, Object?>)['name'] as String;

http.Response _page(http.BaseRequest request) {
  final page = _pages[request.url.queryParameters['cursor']];
  if (page == null) return http.Response('', 404);
  return http.Response(
    jsonEncode({
      'data': [
        for (final row in page.rows) {'name': row},
      ],
      'extensions': {
        'metadata': {
          'pagination': {'next_cursor': page.next},
        },
      },
    }),
    200,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  test(
    'walks every page of a listing decoded off the calling isolate',
    () async {
      final asked = <String?>[];
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        decodeOffIsolateAbove: 0,
        httpClient: MockClient((request) async {
          asked.add(request.url.queryParameters['cursor']);
          return _page(request);
        }),
      );
      final rows = await client
          .walk(_list, decodeRow: _name, pageSize: 2)
          .toList();
      expect(rows, ['a', 'b', 'c', 'd']);
      expect(asked, [null, 'c2', 'c3']);
      await client.close();
    },
  );

  test(
    'walks every page decoded on the calling isolate below the threshold',
    () async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((request) async => _page(request)),
      );
      final rows = await client
          .walk(_list, decodeRow: _name, pageSize: 2)
          .toList();
      expect(rows, ['a', 'b', 'c', 'd']);
      await client.close();
    },
  );

  test("carries the caller's own headers on every page", () async {
    final seen = <String?>[];
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((request) async {
        seen.add(request.headers['X-Trace']);
        return _page(request);
      }),
    );
    final rows = await client
        .walk(
          _list,
          decodeRow: _name,
          pageSize: 2,
          headers: const {'X-Trace': 'walk-1'},
        )
        .toList();
    expect(rows, ['a', 'b', 'c', 'd']);
    expect(seen, ['walk-1', 'walk-1', 'walk-1']);
    await client.close();
  });

  test(
    'refuses a header the client writes itself, before any request',
    () async {
      var requests = 0;
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((request) async {
          requests += 1;
          return _page(request);
        }),
      );
      await expectLater(
        client
            .walk(
              _list,
              decodeRow: _name,
              headers: const {'x-api-key': 'pk_other'},
            )
            .toList(),
        throwsA(isA<ConfigurationException>()),
      );
      expect(requests, 0);
      await client.close();
    },
  );

  group('PageWalk', () {
    /// A page of [_pages] as the printed page method answers it, after a microtask, recording the
    /// query it was handed and the signal it was asked under.
    Future<Response<List<String>, rest_schema.ListMetadata>> page(
      rest_schema.GetItinerariesQuery query,
      List<rest_schema.GetItinerariesQuery> asked, [
      List<AbortSignal>? signals,
      AbortSignal? signal,
    ]) async {
      asked.add(query);
      if (signal != null) signals?.add(signal);
      await Future<void>.delayed(Duration.zero);
      final read = _pages[query.cursor] ?? (rows: ['x'], next: query.cursor);
      return Response(
        data: read.rows,
        metadata: rest_schema.ListMetadata(
          pagination: rest_schema.PaginationMetadata(
            limit: query.limit ?? 0,
            next_cursor: read.next,
          ),
        ),
        status: 200,
        headers: const {},
        requestId: 'req_${query.cursor}',
      );
    }

    test('walks a listing through its page method, a row at a time', () async {
      final asked = <rest_schema.GetItinerariesQuery>[];
      final walk = PageWalk(
        query: const rest_schema.GetItinerariesQuery(q: 'mont blanc', limit: 7),
        pageSize: 2,
        page: (query, signal) => page(query, asked),
      );
      expect(await walk.toList(), ['a', 'b', 'c', 'd']);
      expect([for (final query in asked) query.cursor], [null, 'c2', 'c3']);
      expect([for (final query in asked) query.limit], [2, 2, 2]);
      expect([for (final query in asked) query.q], everyElement('mont blanc'));
    });

    test('starts from the cursor its query holds', () async {
      final asked = <rest_schema.GetItinerariesQuery>[];
      final rows = await PageWalk(
        query: const rest_schema.GetItinerariesQuery(cursor: 'c2'),
        page: (query, signal) => page(query, asked),
      ).toList();
      expect(rows, ['c', 'd']);
      expect([for (final query in asked) query.cursor], ['c2', 'c3']);
      expect(asked.first.limit, PageWalk.defaultPageSize);
    });

    test('stops at its ceiling on requests, raising nothing', () async {
      final asked = <rest_schema.GetItinerariesQuery>[];
      final rows = await PageWalk(
        query: const rest_schema.GetItinerariesQuery(),
        maxPages: 1,
        page: (query, signal) => page(query, asked),
      ).toList();
      expect(rows, ['a', 'b']);
      expect(asked, hasLength(1));
    });

    test(
      'hands on the rows of a page naming a cursor it sent, then refuses it',
      () async {
        final asked = <rest_schema.GetItinerariesQuery>[];
        final rows = <String>[];
        final walk = PageWalk(
          query: const rest_schema.GetItinerariesQuery(cursor: 'loop'),
          page: (query, signal) => page(query, asked),
        );
        await expectLater(
          walk.forEach(rows.add),
          throwsA(
            isA<ApiException>()
                .having((error) => error.status, 'status', 200)
                .having((error) => error.requestId, 'requestId', 'req_loop'),
          ),
        );
        expect(rows, ['x']);
        expect(asked, hasLength(1));
      },
    );

    test('refuses a page size out of range before any request', () async {
      final asked = <rest_schema.GetItinerariesQuery>[];
      await expectLater(
        PageWalk(
          query: const rest_schema.GetItinerariesQuery(),
          pageSize: PageWalk.maxPageSize + 1,
          page: (query, signal) => page(query, asked),
        ).toList(),
        throwsA(isA<ConfigurationException>()),
      );
      expect(asked, isEmpty);
    });

    test(
      'aborts the signal a page was handed once its subscription is cancelled',
      () async {
        final asked = <rest_schema.GetItinerariesQuery>[];
        final signals = <AbortSignal>[];
        final walk = PageWalk(
          query: const rest_schema.GetItinerariesQuery(),
          pageSize: 2,
          page: (query, signal) => page(query, asked, signals, signal),
        );
        final first = await walk.first;
        expect(first, 'a');
        expect(signals.single.isAborted, isTrue);
        await Future<void>.delayed(Duration.zero);
        expect(asked, hasLength(1));
      },
    );

    test('is listened to once', () {
      final walk = PageWalk(
        query: const rest_schema.GetItinerariesQuery(),
        page: (query, signal) => page(query, []),
      );
      addTearDown(walk.listen((_) {}).cancel);
      expect(() => walk.listen((_) {}), throwsStateError);
    });
  });
}
