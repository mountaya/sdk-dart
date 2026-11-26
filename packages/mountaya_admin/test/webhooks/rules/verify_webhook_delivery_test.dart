import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_admin/src/webhooks/rules/verify_webhook_delivery.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

const String _secret = 'whsk_test';

String _header(int t, String body) =>
    't=$t,v1=${Hmac(sha256, utf8.encode(_secret)).convert(utf8.encode('$t.$body'))}';

void main() {
  final now = DateTime.fromMillisecondsSinceEpoch(1000000 * 1000, isUtc: true);

  test(
    'a secret without its prefix and a negative tolerance are refused first',
    () {
      expect(
        () => verifyWebhookDelivery('{}', null, 'secret', now: now),
        throwsA(
          isA<ConfigurationException>().having(
            (e) => e.message,
            'message',
            isNot(contains('secret,')),
          ),
        ),
      );
      expect(
        () => verifyWebhookDelivery(
          '{}',
          null,
          _secret,
          tolerance: const Duration(seconds: -1),
          now: now,
        ),
        throwsA(isA<ConfigurationException>()),
      );
    },
  );

  test('a body as bytes verifies as its text does', () {
    const body = '{"id":"e1","type":"organization.updated"}';
    final event = verifyWebhookDelivery(
      utf8.encode(body),
      _header(1000000, body),
      _secret,
      now: now,
    );
    expect(event['id'], 'e1');
  });

  test(
    'a body that verifies and holds no envelope is a ConfigurationException',
    () {
      expect(
        () => verifyWebhookDelivery(
          'not json',
          _header(1000000, 'not json'),
          _secret,
          now: now,
        ),
        throwsA(
          isA<ConfigurationException>().having(
            (e) => e.cause,
            'cause',
            isA<FormatException>(),
          ),
        ),
      );
    },
  );

  // `CONTRACT-GAPS.md`: an empty `v1` is a signature that matches nothing, not a malformed header.
  test('an empty signature is refused for its signature', () {
    expect(
      () => verifyWebhookDelivery('{}', 't=1000000,v1=', _secret, now: now),
      throwsA(
        isA<WebhookSignatureException>().having(
          (e) => e.reason,
          'reason',
          WebhookSignatureReason.signature,
        ),
      ),
    );
  });

  test('an uppercase signature is another byte and does not verify', () {
    const body = '{}';
    expect(
      () => verifyWebhookDelivery(
        body,
        _header(
          1000000,
          body,
        ).toUpperCase().replaceFirst('T=', 't=').replaceFirst('V1=', 'v1='),
        _secret,
        now: now,
      ),
      throwsA(
        isA<WebhookSignatureException>().having(
          (e) => e.reason,
          'reason',
          WebhookSignatureReason.signature,
        ),
      ),
    );
  });
}
