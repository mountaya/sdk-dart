import 'package:meta/meta.dart';

/// The reason an `AbortSignal` settles a call with where its abort named none.
///
/// It is a caller's cancellation, never a failure of the API, so it is no class of the error
/// ladder and nothing the client repeats.
@immutable
final class AbortedException implements Exception {
  /// The reason of an abort that named none.
  const AbortedException();

  @override
  String toString() => 'AbortedException: the call was aborted by its caller.';
}
