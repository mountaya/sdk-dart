import 'dart:async';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/engines/mountaya.dart'
    show ClientMapReads;
import 'package:mountaya_client/src/generated/package_version.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

/// A session as `postSession` answers it, minted without `user_id` and living an hour from now.
rest_schema.Session _session(String token) => rest_schema.Session(
  token: token,
  user_id: null,
  expires_at: clock.now().add(const Duration(hours: 1)),
);

final class _Closing extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError();

  @override
  void close() => closed = true;
}

void main() {
  group('mapRequestHeaders', () {
    test('answers a Tile API request with the credential and the language', () {
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: const SessionToken.value('sess_abc'),
        ),
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      expect(
        client.mapRequestHeaders(
          Uri.parse('https://tiles.mountaya.com/v1/zones/12/2093/1425'),
        ),
        {
          'X-API-Key': 'pk_test_abc',
          'X-Session-Token': 'sess_abc',
          'Accept-Language': '*',
          'X-Mountaya-Client': 'mountaya-dart/$packageVersion',
        },
      );
    });

    test('answers null for any other host a style names', () {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      for (final url in [
        'https://tiles.mountaya.com.example.net/v1/zones',
        'https://user@tiles.mountaya.com/v1/zones',
        'http://tiles.mountaya.com/v1/zones',
        'https://api.mountaya.com/v1/zones',
      ]) {
        expect(client.mapRequestHeaders(Uri.parse(url)), isNull, reason: url);
      }
    });

    test("sends a share token alone with the visitor's cookie", () {
      final client = Mountaya(
        credential: Credential.share(
          token: 'share_abc',
          cookies: (url) => 'visitor=7',
        ),
        language: 'fr',
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      expect(
        client.mapRequestHeaders(
          Uri.parse('https://tiles.mountaya.com/v1/collections/c/1/2/3'),
        ),
        {
          'X-Share-Token': 'share_abc',
          'Accept-Language': 'fr',
          'X-Mountaya-Client': 'mountaya-dart/$packageVersion',
          'Cookie': 'visitor=7',
        },
      );
    });

    // A map's native loader carries no header value past ASCII either, so the visitor's cookie is
    // held to what a request of the client's own holds it to.
    test("refuses a visitor's cookie no header carries", () {
      for (final cookies in const [
        'visitor=Zoé',
        'visitor=7\r\nX-Other: 1',
        'visitor=\t7',
      ]) {
        final client = Mountaya(
          credential: Credential.share(
            token: 'share_abc',
            cookies: (url) => cookies,
          ),
          httpClient: MockClient((_) async => http.Response('', 200)),
        );
        expect(
          () => client.mapRequestHeaders(
            Uri.parse('https://tiles.mountaya.com/v1/collections/c/1/2/3'),
          ),
          throwsA(isA<ConfigurationException>()),
          reason: cookies,
        );
        expect(
          client.mapRequestHeaders(Uri.parse('https://fonts.example.test/a')),
          isNull,
          reason: 'a request to another host reads no cookie',
        );
      }
    });

    test('is told each time the engine changes the headers', () async {
      final engine = SessionTokenEngine(
        mint: () async => _session('sess_minted'),
      );
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.source(engine),
        ),
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      final changes = client.mapHeaderChanges.first;
      await changes;
      await pumpEventQueue();
      expect(
        client.mapRequestHeaders(
          Uri.parse('https://tiles.mountaya.com/v1/zones/1/2/3'),
        )?['X-Session-Token'],
        'sess_minted',
      );
      await client.close();
    });

    test('is told as a session token a function answers reads otherwise, '
        'by a request of the client\'s own too', () async {
      var token = 'sess_one';
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.function(() => token),
        ),
        httpClient: MockClient(
          (_) async => http.Response(
            '{"data":{"id":"usr"}}',
            200,
            headers: const {'content-type': 'application/json'},
          ),
        ),
      );
      var told = 0;
      final changes = client.mapHeaderChanges.listen((_) => told += 1);
      addTearDown(changes.cancel);
      final tile = Uri.parse('https://tiles.mountaya.com/v1/zones/1/2/3');
      expect(client.mapRequestHeaders(tile)?['X-Session-Token'], 'sess_one');
      expect(client.mapRequestHeaders(tile)?['X-Session-Token'], 'sess_one');
      await pumpEventQueue();
      expect(
        told,
        0,
        reason: 'a read answering as the one before tells nothing',
      );

      token = 'sess_two';
      try {
        await client.studio.layers.getLayers();
      } on MountayaException {
        // What the answer decodes to is not this test's: the request read the token.
      }
      await pumpEventQueue();
      expect(told, 1);
      expect(client.mapRequestHeaders(tile)?['X-Session-Token'], 'sess_two');
      await pumpEventQueue();
      expect(told, 1);
      expect(
        client.credential,
        isA<PublishableCredential>().having(
          (key) => key.sessionToken,
          'sessionToken',
          isA<FunctionSessionToken>(),
        ),
        reason: 'the credential reads as the client was handed it',
      );
      await client.close();
    });

    test('is told as the visitor\'s cookies for the Tile API read otherwise, '
        'by a request of the client\'s own to the Tile API too', () async {
      var visitor = 'visitor=1';
      final asked = <Uri>[];
      final client = Mountaya(
        credential: Credential.share(
          token: 'share_abc',
          cookies: (url) {
            asked.add(url);
            return url.host == 'tiles.mountaya.com' ? visitor : 'api=1';
          },
        ),
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      var told = 0;
      final changes = client.mapHeaderChanges.listen((_) => told += 1);
      addTearDown(changes.cancel);
      final tile = Uri.parse('https://tiles.mountaya.com/v1/collections/c');
      expect(client.mapRequestHeaders(tile)?['Cookie'], 'visitor=1');
      // A request to another surface reads that surface's cookies, which
      // no map sends.
      try {
        await client.studio.layers.getLayers();
      } on MountayaException {
        // What the answer decodes to is not this test's.
      }
      await pumpEventQueue();
      expect(told, 0);

      visitor = 'visitor=2';
      try {
        await client.tiles.getCollectionSpecification(collection_id: 'c');
      } on MountayaException {
        // What the answer decodes to is not this test's.
      }
      await pumpEventQueue();
      expect(told, 1);
      expect(client.mapRequestHeaders(tile)?['Cookie'], 'visitor=2');
      await pumpEventQueue();
      expect(
        told,
        1,
        reason: 'a read answering as the one before tells nothing',
      );
      expect(asked, hasLength(4), reason: 'each read asks the source once');
      await client.close();
    });

    test('is told nothing for the snapshot the client listened at', () async {
      var mints = 0;
      final engine = SessionTokenEngine(
        mint: () async {
          mints += 1;
          return _session('sess_$mints');
        },
      );
      final holding = engine.subscribe().listen((_) {});
      addTearDown(holding.cancel);
      await pumpEventQueue();
      expect(engine.snapshot.token, 'sess_1');
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.source(engine),
        ),
        httpClient: MockClient((_) async => http.Response('', 200)),
      );
      var told = 0;
      final changes = client.mapHeaderChanges.listen((_) => told += 1);
      addTearDown(changes.cancel);
      await pumpEventQueue();
      expect(told, 0);
      engine.refresh();
      await pumpEventQueue();
      expect(told, greaterThan(0));
      expect(
        client.mapRequestHeaders(
          Uri.parse('https://tiles.mountaya.com/v1/zones/1/2/3'),
        )?['X-Session-Token'],
        'sess_2',
      );
      await client.close();
    });
  });

  test('close leaves open a client it was handed', () async {
    final handed = _Closing();
    await Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: handed,
    ).close();
    expect(handed.closed, isFalse);
  });

  test('refuses a language no header carries', () {
    expect(
      () => Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        language: 'f\nr',
      ),
      throwsA(isA<ConfigurationException>()),
    );
  });

  test('a credential is written in one line with dot shorthands', () async {
    final sessions = SessionTokenEngine(mint: () async => _session('sess_a'));
    final client = Mountaya(
      credential: .publishable(
        key: 'pk_test_abc',
        sessionToken: .source(sessions),
      ),
      httpClient: MockClient((_) async => http.Response('', 200)),
    );
    await client.close();
  });

  group('a binary answer', () {
    Future<BinaryResponse> export(Map<String, String> headers) {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient(
          (_) async => http.Response.bytes([1, 2, 3], 200, headers: headers),
        ),
      );
      return client.studio.itineraries.getItineraryExport(
        itinerary_id: 'it',
        query: const rest_schema.GetItineraryExportQuery(
          format: rest_schema.ExportFormat.gpx,
        ),
      );
    }

    test('is its bytes, with the content type the server chose', () async {
      final answer = await export({'content-type': 'application/gpx+xml'});
      expect(answer.bytes, [1, 2, 3]);
      expect(answer.contentType, 'application/gpx+xml');
      expect(answer.status, 200);
    });

    test('is read as octet-stream where the answer names no type', () async {
      final answer = await export(const {});
      expect(answer.contentType, 'application/octet-stream');
    });
  });

  test('a value its toJson refuses fails the future, never the call', () async {
    var sent = 0;
    final client = Mountaya(
      credential: Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ),
      httpClient: MockClient((_) async {
        sent += 1;
        return http.Response('', 500);
      }),
    );
    final Future<Object?> answer;
    try {
      answer = client.studio.itineraries.patchItineraryWaypoint(
        itinerary_id: 'itn',
        waypoint_id: 'wpt',
        body: rest_schema.WaypointUpdateParams()
          ..contact = (rest_schema.WaypointContact()
            ..website = const Url('/refuge/no-scheme')),
      );
    } on Object catch (thrown) {
      fail('the call threw $thrown rather than answer a future');
    }
    await expectLater(
      answer,
      throwsA(
        isA<ConfigurationException>().having(
          (error) => error.message,
          'message',
          contains('is not a URL'),
        ),
      ),
    );
    expect(sent, 0);
  });

  group('a map read', () {
    test('reads an address of the Tile API under the map credential', () async {
      final sent = <http.Request>[];
      final client = Mountaya(
        credential: Credential.share(token: 'share_abc'),
        baseUrls: BaseUrls(tiles: Uri.parse('https://tiles.test/base')),
        httpClient: MockClient((request) async {
          sent.add(request);
          return http.Response.bytes([7], 200);
        }),
      );
      addTearDown(client.close);
      final answer = await client.readMapAddress(
        Uri.parse('https://tiles.test/base/v1/elevation/12/2128/1462?v=2'),
        operationId: 'getElevationTile',
      );
      expect(answer.bytes, [7]);
      expect(
        sent.single.url.toString(),
        'https://tiles.test/base/v1/elevation/12/2128/1462?v=2',
      );
      expect(sent.single.headers['x-share-token'], 'share_abc');
    });

    test(
      'refuses an address outside the Tile API before any request',
      () async {
        var sent = 0;
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((_) async {
            sent += 1;
            return http.Response.bytes([7], 200);
          }),
        );
        addTearDown(client.close);
        await expectLater(
          client.readMapAddress(
            Uri.parse('https://elsewhere.test/elevation.json'),
            operationId: 'getElevationTileJson',
          ),
          throwsA(isA<ConfigurationException>()),
        );
        expect(sent, 0);
      },
    );

    test("an organization read's attempt waits the transport's budget", () {
      final standard = Mountaya(
        credential: Credential.publishable(key: 'pk_a'),
      );
      final patient = Mountaya(
        credential: Credential.publishable(key: 'pk_a'),
        timeout: const Duration(seconds: 50),
      );
      addTearDown(standard.close);
      addTearDown(patient.close);
      expect(standard.organizationReadBudget, const Duration(seconds: 35));
      expect(patient.organizationReadBudget, const Duration(seconds: 50));
    });
  });
}
