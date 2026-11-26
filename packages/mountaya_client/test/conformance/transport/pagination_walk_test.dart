import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.pagination.walk`: the case's listing walked through `Mountaya.walk` over the model's
/// `getOrganizationMembers`, a client answering the page whose cursor each request carries.
///
/// Every request is read back: the `limit` and the `cursor` it carried, and the rest of its query.
/// A row is a member whose `user_id` is its number in the listing, so the rows a walk answered are
/// compared as a count where they are the listing's first, and as the numbers otherwise.
void main() {
  conformance('transport.pagination.walk', (c) {
    final defaults = c.fixture.defaults ?? const {};
    expect(c.fixture.constants?['maxPageSize'], 100);
    expect(defaults['pageSize'], 50);
    expect(defaults['maxPages'], isNull);
    final input = c.inputMap;
    final options = (input['options'] as Map<String, Object?>?) ?? const {};
    final pages = {
      for (final item in input['pages'] as List<Object?>)
        (item as Map<String, Object?>)['cursor'] as String?: (
          from: (item['from'] as num).toInt(),
          count: (item['count'] as num).toInt(),
          next: item['next'] as String?,
        ),
    };
    final query = (input['query'] as Map<String, Object?>?) ?? const {};
    final abortAfter = (input['abortAfterRows'] as num?)?.toInt();
    final answer = onFakeTime((async) {
      final requests = <Map<String, String>>[];
      final lister = _Lister(pages, requests);
      final client = scriptedMountaya(lister, credential: withSession);
      final signal = AbortSignal();
      final reason = Exception('the caller\'s own reason');
      final rows = <int>[];
      final ended = Completer<String>();
      final listening = client
          .walk<int>(
            modelOperation('getOrganizationMembers'),
            decodeRow: (json) =>
                int.parse((json as Map<String, Object?>)['user_id'] as String),
            pathParameters: const {'organization_id': 'org'},
            query: query,
            pageSize: (options['pageSize'] as num?)?.toInt() ?? 50,
            maxPages: (options['maxPages'] as num?)?.toInt(),
            options: RequestOptions(signal: signal),
          )
          .listen(
            (row) {
              rows.add(row);
              if (abortAfter != null && rows.length >= abortAfter) {
                signal.abort(reason);
              }
            },
            onError: (Object error) {
              if (!ended.isCompleted) {
                ended.complete(nameOf(error, reason: reason));
              }
            },
            onDone: () {
              if (!ended.isCompleted) ended.complete('ended');
            },
          );
      final outcome = follow(async, ended.future).value;
      unawaited(listening.cancel());
      final limits = {for (final request in requests) request['limit']};
      expect(limits.length <= 1, isTrue, reason: 'the limits differ: $limits');
      final rest = {
        for (final request in requests)
          jsonEncode({
            for (final MapEntry(:key, :value) in request.entries)
              if (key != 'limit' && key != 'cursor') key: value,
          }),
      };
      expect(rest.length <= 1, isTrue, reason: 'the queries differ: $rest');
      final first = pages[query['cursor'] as String?]?.from ?? 0;
      final listed = [for (var i = 0; i < rows.length; i++) i];
      return {
        'cursors': [for (final request in requests) request['cursor']],
        'limit': limits.isEmpty ? null : int.parse(limits.single ?? ''),
        'outcome': outcome,
        'query': rest.isEmpty
            ? <String, Object?>{}
            : jsonDecode(rest.single) as Map<String, Object?>,
        'rows': first == 0 && _sameList(rows, listed) ? rows.length : rows,
      };
    });
    expectAgrees(answer, c.expect);
  });
}

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// An exchange that answers each request with the page whose cursor it carries, and records what
/// each carried.
final class _Lister extends http.BaseClient {
  _Lister(this.pages, this.requests);

  final Map<String?, ({int from, int count, String? next})> pages;
  final List<Map<String, String>> requests;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final query = request.url.queryParameters;
    requests.add(query);
    final cursor = query['cursor'];
    final page = pages[cursor];
    if (page == null) fail('no page is named by the cursor `$cursor`');
    final body = jsonBody({
      'data': [
        for (var row = page.from; row < page.from + page.count; row++)
          {'user_id': '$row', 'role': 'member'},
      ],
      'extensions': {
        'metadata': {
          'pagination': {'limit': query['limit'], 'next_cursor': page.next},
        },
      },
    });
    return http.StreamedResponse(Stream.value(body), 200);
  }
}
