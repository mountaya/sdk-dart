import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/facts.dart';
import 'package:test/test.dart';

/// What the printed surface makes of the description's edges `CONTRACT-GAPS.md` lists under "The
/// description": the `Error` component, the preview's form, a required key whose value may be
/// null, and what a printed type shows a log.
void main() {
  test('the Error component is an envelope, printed as no type of its own', () {
    for (final name in ['Error', 'Errors', 'InternalErrorResponse']) {
      expect(restRoundTrips.containsKey(name), isFalse, reason: name);
      expect(tileRoundTrips.containsKey(name), isFalse, reason: name);
    }
  });

  test(
    "the preview's form is PostItineraryPreviewMultipartBody, its file part a name and bytes "
    'sent as application/octet-stream',
    () async {
      final sent = <http.Request>[];
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.minted(
            rest_schema.Session(
              token: 'sess_abc',
              user_id: 'u1',
              expires_at: DateTime.utc(2100),
            ),
          ),
        ),
        httpClient: MockClient((request) async {
          sent.add(request);
          return http.Response('{"data":null}', 500);
        }),
        retry: const RetryPolicy(maxRetries: 0),
      );
      await expectLater(
        client.studio.itineraries.postItineraryPreview(
          body: rest_schema.PostItineraryPreviewMultipartBody(
            provider: rest_schema.ImportProvider.gpx,
            file: Uint8List.fromList(utf8.encode('<gpx/>')),
            activity_id: 'hiking',
          ),
        ),
        throwsA(isA<ServerException>()),
      );
      expect(
        sent.single.body,
        contains(
          'Content-Disposition: form-data; name="file"\r\n'
          'Content-Type: application/octet-stream\r\n\r\n<gpx/>\r\n',
        ),
      );
      expect(sent.single.body, isNot(contains('filename=')));
      await client.close();
    },
  );

  test(
    'a required key whose value may be null reads null left out, and is always written',
    () {
      final session = rest_schema.Session.fromJson({
        'token': 'sess_abc',
        'expires_at': '2026-03-14T00:00:00Z',
      });
      expect(session.user_id, isNull);
      expect(session.toJson(), {
        'expires_at': '2026-03-14T00:00:00.000Z',
        'user_id': null,
        'token': 'sess_abc',
      });
    },
  );

  test('a printed Session shows a log nothing of its token', () {
    final session = rest_schema.Session(
      token: 'sess_secret',
      user_id: 'u1',
      expires_at: DateTime.utc(2100),
    );
    expect(session.toString(), "Instance of 'Session'");
    expect(
      SessionToken.minted(session).toString(),
      'SessionToken.minted(sess_…)',
    );
  });
}
