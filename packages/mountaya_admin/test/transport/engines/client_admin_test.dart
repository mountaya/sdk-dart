import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

/// A session as `postSession` answers it.
const Map<String, Object?> _minted = {
  'token': 'sess_minted',
  'expires_at': '2100-01-01T00:00:00Z',
  'user_id': 'usr_7a4e',
};

/// A client of [credential] whose Map Studio API is [rest], recording every request it sends in
/// [sent] and answering each with [data] in an envelope.
Mountaya _client(
  Credential credential,
  List<http.Request> sent, {
  Uri? rest,
  Object? data = _minted,
  void Function(ResponseReport report)? onResponse,
}) => Mountaya(
  credential: credential,
  language: 'fr',
  baseUrls: rest == null ? null : BaseUrls(rest: rest),
  retry: const RetryPolicy(maxRetries: 0),
  onResponse: onResponse,
  httpClient: MockClient((request) async {
    sent.add(request);
    return http.Response(
      jsonEncode({'data': data}),
      200,
      headers: {'content-type': 'application/json', 'x-request-id': 'req_1'},
    );
  }),
);

/// `ClientAdmin`: importing the unit hangs the `admin` group on the client, and every call it
/// makes goes through the very client it is read on (SPEC.md section 3).
void main() {
  test(
    'a server mints a session through the client it reads admin on, its credential, language '
    'and identity carried, its answer the core\'s Session',
    () async {
      final sent = <http.Request>[];
      final reports = <ResponseReport>[];
      final server = _client(
        SecretCredential('sk_test_0a1b'),
        sent,
        onResponse: reports.add,
      );
      final minted = await server.admin.sessions.postSession(
        body: const admin_schema.SessionCreateParams(
          publishable_key: 'pk_test_2c3d',
          user_id: 'usr_7a4e',
        ),
      );
      final rest_schema.Session session = minted.data;
      expect(session.token, 'sess_minted');
      expect(session.user_id, 'usr_7a4e');
      expect(minted.requestId, 'req_1');
      final request = sent.single;
      expect(request.method, 'POST');
      expect(request.url, Uri.parse('https://api.mountaya.com/v1/sessions'));
      expect(request.headers['X-API-Key'], 'sk_test_0a1b');
      expect(request.headers['Accept-Language'], 'fr');
      expect(
        request.headers['X-Mountaya-Client'],
        startsWith('mountaya-dart/'),
      );
      expect(jsonDecode(request.body), {
        'publishable_key': 'pk_test_2c3d',
        'user_id': 'usr_7a4e',
      });
      expect(
        [for (final report in reports) report.operationId],
        ['postSession'],
      );
      await server.close();
    },
  );

  test(
    'each client calls the unit through itself, never through another',
    () async {
      final sentA = <http.Request>[];
      final sentB = <http.Request>[];
      final a = _client(
        SecretCredential('sk_test_aaaa'),
        sentA,
        rest: Uri.parse('https://a.example.com'),
      );
      final b = _client(
        SecretCredential('sk_test_bbbb'),
        sentB,
        rest: Uri.parse('https://b.example.com'),
      );
      const body = admin_schema.SessionCreateParams(
        publishable_key: 'pk_test_1',
      );
      await b.admin.sessions.postSession(body: body);
      await a.admin.sessions.postSession(body: body);
      expect(sentA.single.url.host, 'a.example.com');
      expect(sentA.single.headers['X-API-Key'], 'sk_test_aaaa');
      expect(sentB.single.url.host, 'b.example.com');
      expect(sentB.single.headers['X-API-Key'], 'sk_test_bbbb');
      await a.close();
      await b.close();
    },
  );

  test(
    'a call of the unit is held to the core\'s rules: a credential its operation does not take '
    'is refused before any request',
    () async {
      final sent = <http.Request>[];
      final app = _client(Credential.publishable(key: 'pk_test_2c3d'), sent);
      await expectLater(
        app.admin.sessions.postSession(
          body: const admin_schema.SessionCreateParams(
            publishable_key: 'pk_test_2c3d',
          ),
        ),
        throwsA(isA<ConfigurationException>()),
      );
      expect(sent, isEmpty);
      await app.close();
    },
  );
}
