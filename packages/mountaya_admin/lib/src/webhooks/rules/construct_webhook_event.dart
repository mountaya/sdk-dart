import 'package:mountaya_client/mountaya_client.dart'
    show ConfigurationException;

import '../../generated/webhooks/webhook_event.dart';
import 'verify_webhook_delivery.dart';

/// Verifies a webhook delivery and returns the event its body holds, typed by its `type`, or an
/// `UnknownWebhookEvent` holding the envelope where this build cannot type it
/// (`transport.webhooks.verify-signature`).
///
/// It verifies the delivery and reads it with the printed `WebhookEvent.fromJson`: the secret and
/// the tolerance are checked first, then the header, the signature and the time, and only a body
/// that holds no envelope at all is a `ConfigurationException` carrying the decoder's failure. An
/// event a later contract adds is delivered as `UnknownWebhookEvent`, so a receiver still
/// acknowledges it and deduplicates it by its `id`.
///
/// It is the admin unit's, and exists on the Dart VM alone, behind the barrel's conditional export:
/// a delivery is received by a server, and the endpoint's secret never ships in an app. A refusal
/// is a `WebhookSignatureException`, of the family `isMountayaException` recognises by its name.
WebhookEvent constructWebhookEvent(
  Object rawBody,
  String? signatureHeader,
  String secret, {
  Duration tolerance = const Duration(seconds: 300),
  DateTime? now,
}) {
  final envelope = verifyWebhookDelivery(
    rawBody,
    signatureHeader,
    secret,
    tolerance: tolerance,
    now: now,
  );
  try {
    return WebhookEvent.fromJson(envelope);
  } on Object catch (failure, stack) {
    throw ConfigurationException(
      'The body verified, and holds no webhook event: not even the envelope every event is '
      'delivered in reads.',
      cause: failure,
      causeStackTrace: stack,
    );
  }
}
