/// An answer a test gave a `ScriptedRouteRequest` that was answered already,
/// which is a mistake in the test: a route request is answered once, by every
/// route source.
///
/// It is a [StateError], an error in the program rather than a failure to
/// handle, so a test that means to prove a second answer is refused expects
/// it with `throwsStateError` or `throwsA(isA<ScriptedAnswerError>())`.
final class ScriptedAnswerError extends StateError {
  /// The refusal of a second answer, its [message] naming the request.
  ScriptedAnswerError(super.message);

  @override
  String toString() => 'ScriptedAnswerError: $message';
}
