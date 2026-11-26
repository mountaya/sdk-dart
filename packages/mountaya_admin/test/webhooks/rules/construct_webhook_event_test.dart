import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

const String _secret = 'whsk_test';

String _header(int t, String body) =>
    't=$t,v1=${Hmac(sha256, utf8.encode(_secret)).convert(utf8.encode('$t.$body'))}';

/// A delivery's envelope as the API writes it, of [type].
String _envelope(String type) => jsonEncode({
  'id': '019a8eed-e1ad-7753-b049-b0e20d79577a',
  'object': 'webhook_event',
  'type': type,
  'api_version': '0.8.0',
  'created_at': '2026-11-14T09:12:44Z',
  'organization_id': 'd5a83e17-92c6-4b0f-a7d3-1e6482f9c05b',
  'task': 'organization.member.update',
  'related_object': {
    'type': 'organization.member',
    'id': '7a4e1c98-3b52-4f60-9d81-c05e2f7a83b1',
  },
  'data': {
    'object': {
      'object': 'organization.member',
      'user_id': '7a4e1c98-3b52-4f60-9d81-c05e2f7a83b1',
      'role': 'contributor',
      'joined_at': '2026-03-11T14:02:09Z',
    },
    'previous_attributes': {'role': 'viewer'},
  },
  'actor': {'type': 'user', 'user_id': '1b9d4e72-0c35-4a8f-b6e1-5f2c7d904a18'},
});

/// `CONTRACT-GAPS.md`, `transport.webhooks.verify-signature`: what a typed language answers for a
/// body that verifies, by what its types read of it.
void main() {
  final now = DateTime.fromMillisecondsSinceEpoch(1000000 * 1000, isUtc: true);
  WebhookEvent construct(String body) =>
      constructWebhookEvent(body, _header(1000000, body), _secret, now: now);

  test('a body that verifies is read as its typed event', () {
    final event = construct(_envelope('organization.member.updated'));
    expect(event, isNot(isA<UnknownWebhookEvent>()));
    expect(event.type, 'organization.member.updated');
  });

  test(
    'an envelope whose type this build does not read is unknown, holding it',
    () {
      final event = construct(_envelope('organization.member.renamed'));
      expect(event, isA<UnknownWebhookEvent>());
      expect(event.id, '019a8eed-e1ad-7753-b049-b0e20d79577a');
      expect(event.envelope.task, 'organization.member.update');
    },
  );

  test(
    'a delivery that does not verify is a MountayaException, which `on MountayaException` catches',
    () {
      final body = _envelope('organization.member.updated');
      Object? caught;
      try {
        constructWebhookEvent(body, 't=1000000,v1=0000', _secret, now: now);
      } on MountayaException catch (failure) {
        caught = failure;
      }
      expect(
        caught,
        isA<WebhookSignatureException>()
            .having((refusal) => refusal.name, 'name', 'WebhookSignatureError')
            .having(
              (refusal) => refusal.reason,
              'reason',
              WebhookSignatureReason.signature,
            ),
      );
    },
  );

  test(
    'a body that verifies and holds no envelope is a ConfigurationException',
    () {
      expect(
        () => construct('{"id":"019a8eed-e1ad-7753-b049-b0e20d79577a"}'),
        throwsA(
          isA<ConfigurationException>().having(
            (error) => error.cause,
            'cause',
            isA<FormatException>(),
          ),
        ),
      );
    },
  );
}
