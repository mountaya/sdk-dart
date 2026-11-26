/// Webhook deliveries: the verification of a delivery Mountaya signed, and its reading as the
/// printed event it carries (SPEC.md section 4).
///
/// Only a Dart server or a command-line tool may name them, so the barrel reaches this library
/// through the server library's conditional export alone.
library;

export 'rules/construct_webhook_event.dart' show constructWebhookEvent;
