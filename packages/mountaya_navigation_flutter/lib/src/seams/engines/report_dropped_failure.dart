import 'package:flutter/foundation.dart';

/// Writes [failure], which [source] dropped since the app gave it no `onError`, to the console
/// once, in a debug build alone, as `sdk-swift` prints a dropped failure under `#if DEBUG` and
/// `sdk-kotlin` logs it where the app is debuggable (SPEC.md section 8): a profile or release build
/// writes nothing.
///
/// A developer who forgot `onError` sees what the app missed, and the app goes on as it would have.
void reportDroppedFailure(String source, Object failure) {
  if (!kDebugMode) return;
  debugPrint(
    '$source dropped a failure, since the app gave it no onError: $failure',
  );
}
