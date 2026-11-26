import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/errors/contracts/mountaya_exception.dart'
    show WebhookSignatureException;
import 'package:mountaya_client/src/errors/contracts/webhook_signature_reason.dart';
import 'package:test/test.dart';

/// The refusal of a webhook delivery (SPEC.md section 4): a row of the ladder, which the admin
/// unit's barrel publishes and the client's leaves out, of the family by the name it declares, and
/// never an error the API answered.
void main() {
  final refusal = WebhookSignatureException(
    WebhookSignatureReason.timestamp,
    message: 'The delivery was signed too long ago.',
  );

  test(
    'is a MountayaException declaring the contract\'s name, which the predicates read',
    () {
      expect(refusal, isA<MountayaException>());
      expect(refusal, isNot(isA<ApiException>()));
      expect(refusal.name, 'WebhookSignatureError');
      expect(isMountayaException(refusal), isTrue);
      expect(isApiException(refusal), isFalse);
    },
  );

  test('carries its reason, and shows a log its name and its message', () {
    expect(refusal.reason, WebhookSignatureReason.timestamp);
    expect(refusal.reason.value, 'timestamp');
    expect(refusal.message, 'The delivery was signed too long ago.');
    expect(
      '$refusal',
      'WebhookSignatureError: The delivery was signed too long ago.',
    );
  });
}
