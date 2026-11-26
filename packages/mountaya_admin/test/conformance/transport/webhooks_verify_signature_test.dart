import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';

/// `transport.webhooks.verify-signature`: the case's body, header and secret handed to the public
/// `constructWebhookEvent` as the text that arrived, its clock stated as the case's `now` and its
/// tolerance the case's where it states one, answered with the `id` and `type` of the typed event a
/// delivery that verifies holds, `known: false` beside them where the build reads it as an event it
/// does not know, an `UnknownWebhookEvent` holding its envelope, or with the class and the reason
/// of a refusal, a body that verifies and holds no envelope refused as a configuration with no
/// reason.
void main() {
  conformance('transport.webhooks.verify-signature', (c) {
    final input = c.inputMap;
    final seconds = input['now'] as num;
    final now = DateTime.fromMicrosecondsSinceEpoch(
      (seconds * 1e6).round(),
      isUtc: true,
    );
    final tolerance = input['toleranceSeconds'] as num?;
    Map<String, Object?> answer;
    try {
      final body = input['body'] as String;
      final header = input['header'] as String?;
      final secret = input['secret'] as String;
      // A case that states no tolerance is the receiver that names none, so the call leaves it out
      // and the signature's own default holds.
      final event = tolerance == null
          ? constructWebhookEvent(body, header, secret, now: now)
          : constructWebhookEvent(
              body,
              header,
              secret,
              tolerance: Duration(microseconds: (tolerance * 1e6).round()),
              now: now,
            );
      answer = {
        'valid': true,
        'event': {
          'id': event.id,
          'type': event.type,
          if (event is UnknownWebhookEvent) 'known': false,
        },
      };
    } on WebhookSignatureException catch (refusal) {
      answer = {
        'valid': false,
        'error': refusal.name,
        'reason': refusal.reason.value,
      };
    } on ConfigurationException catch (refusal) {
      // A delivery that verifies and holds no envelope: no reason of a signature's refusal.
      answer = {'valid': false, 'error': refusal.name, 'reason': null};
    }
    expectAgrees(answer, c.expect);
  });
}
