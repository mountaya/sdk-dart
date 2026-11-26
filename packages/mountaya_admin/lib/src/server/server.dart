/// What only a Dart server or a command-line tool may name: the verification of a webhook delivery
/// and its reading as its event (SPEC.md section 4).
///
/// The package's barrel reaches this library through one conditional export whose first clause
/// takes `server_stub.dart` wherever `dart:ui` is available, so a Flutter app has no symbol to call:
/// a compile-time barrier, where a run-time check would ship the endpoint's secret and hope.
library;

export '../webhooks/webhooks.dart' show constructWebhookEvent;
