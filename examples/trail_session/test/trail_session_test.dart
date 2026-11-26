import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_trail_session/trail_session.dart';
import 'package:test/test.dart';

/// Stand-ins, never shaped as a key: the scenario gate refuses one anywhere under examples/.
const _publishable = 'pk_trail_session_test';
const _secret = 'sk_trail_session_test';
const _token = 'sess_trail_session_test';

/// The session `postSession` answers under `data`, minted without `user_id`.
const Map<String, Object?> _session = {
  'token': _token,
  'expires_at': '2026-11-23T18:00:00Z',
  'user_id': null,
};

/// A session server over a client whose every request [answer] answers, with no network and no key,
/// listening on a port of the loopback the system picks; closed as the test ends.
///
/// Answers its address, the requests the client sent and the failures it told.
Future<({Uri address, List<http.Request> sent, List<Object> failures})> _serve(
  Future<http.Response> Function(http.Request request) answer,
) async {
  final sent = <http.Request>[];
  final failures = <Object>[];
  final mountaya = Mountaya(
    credential: SecretCredential(_secret),
    retry: RetryPolicy(maxRetries: 0),
    httpClient: MockClient((request) {
      sent.add(request);
      return answer(request);
    }),
  );
  final server = await serveSessions(
    mountaya: mountaya,
    publishableKey: _publishable,
    port: 0,
    onFailure: failures.add,
  );
  addTearDown(() async {
    await server.close();
    await mountaya.close();
  });
  return (
    address: Uri.parse('http://127.0.0.1:${server.port}'),
    sent: sent,
    failures: failures,
  );
}

/// What the server answers [method] at [address]: its status, its body and its headers.
Future<({int status, String body, HttpHeaders headers})> _send(
  String method,
  Uri address,
) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, address);
    final response = await request.close();
    return (
      status: response.statusCode,
      body: await response.transform(utf8.decoder).join(),
      headers: response.headers,
    );
  } finally {
    client.close();
  }
}

http.Response _json(int status, Object? body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test(
    'answers POST /session with the session minted for the publishable '
    'key without user_id, as the object the API answered under data',
    () async {
      final served = await _serve((_) async => _json(201, {'data': _session}));

      final answered = await _send('POST', served.address.resolve(sessionPath));

      expect(answered.status, HttpStatus.ok);
      expect(answered.headers.contentType?.mimeType, 'application/json');
      final body = jsonDecode(answered.body);
      expect(body, isA<Map<String, Object?>>());
      expect(
        (body as Map<String, Object?>).keys,
        unorderedEquals(_session.keys),
      );
      expect(
        rest_schema.Session.fromJson(body),
        rest_schema.Session.fromJson(_session),
      );

      final minted = served.sent.single;
      expect(minted.method, 'POST');
      expect(minted.url.path, '/v1/sessions');
      expect(jsonDecode(minted.body), {'publishable_key': _publishable});
      final headers = {
        for (final MapEntry(:key, :value) in minted.headers.entries)
          key.toLowerCase(): value,
      };
      expect(headers['x-api-key'], _secret);
      expect(served.failures, isEmpty);
    },
  );

  test('answers any other path with 404 and any other method with 405, '
      'minting nothing', () async {
    final served = await _serve((_) async => _json(201, {'data': _session}));

    final elsewhere = await _send('POST', served.address.resolve('/sessions'));
    expect(elsewhere.status, HttpStatus.notFound);
    final root = await _send('GET', served.address.resolve('/'));
    expect(root.status, HttpStatus.notFound);

    final read = await _send('GET', served.address.resolve(sessionPath));
    expect(read.status, HttpStatus.methodNotAllowed);
    expect(read.headers.value(HttpHeaders.allowHeader), 'POST');
    final removed = await _send('DELETE', served.address.resolve(sessionPath));
    expect(removed.status, HttpStatus.methodNotAllowed);

    expect(served.sent, isEmpty);
  });

  test('answers a failed mint with 502, naming no key and no token', () async {
    for (final status in [401, 500]) {
      final served = await _serve(
        (_) async => _json(status, {
          'errors': [
            {'code': 'refused', 'message': 'The secret key is refused.'},
          ],
        }),
      );

      final answered = await _send('POST', served.address.resolve(sessionPath));

      expect(answered.status, HttpStatus.badGateway, reason: 'API $status');
      for (final secret in [_publishable, _secret, _token]) {
        expect(answered.body, isNot(contains(secret)), reason: 'API $status');
      }
      expect(served.failures.single, isA<ApiException>());
    }
  });

  group('the keys', () {
    test('are both read from the shell', () {
      final read = readSessionKeys({
        publishableKeyVariable: _publishable,
        secretKeyVariable: _secret,
      });
      expect(read.keys, (publishableKey: _publishable, secretKey: _secret));
      expect(read.refusal, isNull);
    });

    test('refuse to start with one sentence naming each one missing, and '
        'never a key', () {
      final neither = readSessionKeys({});
      expect(neither.keys, isNull);
      expect(
        neither.refusal,
        startsWith(
          'MOUNTAYA_PUBLISHABLE_KEY and MOUNTAYA_SECRET_KEY are not set: ',
        ),
      );

      final noSecret = readSessionKeys({publishableKeyVariable: _publishable});
      expect(noSecret.keys, isNull);
      expect(noSecret.refusal, startsWith('MOUNTAYA_SECRET_KEY is not set: '));
      expect(noSecret.refusal, isNot(contains(_publishable)));

      final blank = readSessionKeys({
        publishableKeyVariable: '  ',
        secretKeyVariable: _secret,
      });
      expect(blank.keys, isNull);
      expect(
        blank.refusal,
        startsWith('MOUNTAYA_PUBLISHABLE_KEY is not set: '),
      );
      expect(blank.refusal, isNot(contains(_secret)));

      for (final refusal in [neither, noSecret, blank]) {
        expect(refusal.refusal, endsWith('.'));
        expect('.'.allMatches(refusal.refusal ?? '').length, 1);
      }
    });

    test('missing, stop the program before it listens', () async {
      final run = await Process.run(
        Platform.resolvedExecutable,
        ['bin/trail_session.dart'],
        environment: {publishableKeyVariable: '', secretKeyVariable: ''},
      );
      expect(run.exitCode, 64);
      expect(
        '${run.stderr}',
        contains(
          'MOUNTAYA_PUBLISHABLE_KEY and MOUNTAYA_SECRET_KEY are not set',
        ),
      );
      expect('${run.stdout}', isEmpty);
    });
  });
}
