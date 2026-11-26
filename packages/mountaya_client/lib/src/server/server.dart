/// What only a Dart server or a command-line tool may name: the secret key (SPEC.md section 4).
///
/// The package's barrel reaches this library through one conditional export whose first clause
/// takes `server_stub.dart` wherever `dart:ui` is available, so a Flutter app has no symbol to call:
/// a compile-time barrier, where a run-time check would ship the credential and hope. The
/// verification of a webhook delivery is the admin unit's, behind a barrier of its own.
library;

export '../credentials/contracts/credential.dart' show SecretCredential;
