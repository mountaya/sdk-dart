import 'package:meta/meta.dart';

import '../contracts/navigation_route.dart';
import 'scripted_answer_error.dart';

/// One route request a `ScriptedNavigationEngine` sent: the [request] the app
/// made, and how the test answers it, once, with [answer] or [fail].
///
/// An answer to a request the engine abandoned, by a stop or a close, or to
/// one a later request replaced while it was in flight, is dropped, as an
/// answer to such a request is by every engine. Answering one does what a
/// route source's answer does, at once: the engine's state after [answer] or
/// [fail] returns is the state the answer left.
final class ScriptedRouteRequest<Request> {
  /// The request for [request], whose answer reaches the engine through
  /// [route] or [failure]; made by `ScriptedNavigationEngine`.
  @internal
  ScriptedRouteRequest(
    this.request, {
    required void Function(NavigationRoute route) route,
    required void Function(Object cause, StackTrace? stackTrace) failure,
  }) : _route = route,
       _failure = failure;

  /// What the app asked a route for, as it made the request.
  final Request request;

  final void Function(NavigationRoute route) _route;
  final void Function(Object cause, StackTrace? stackTrace) _failure;

  bool _isAbandoned = false;
  bool _isAnswered = false;

  /// Whether a stop or a close abandoned the request, so its answer is
  /// dropped.
  bool get isAbandoned => _isAbandoned;

  /// Whether the test answered the request, with a route or a failure.
  bool get isAnswered => _isAnswered;

  /// Answers the request with [route], as a route source answers one.
  ///
  /// Throws a [ScriptedAnswerError] where the request was answered already,
  /// and delivers nothing then: a request is answered once.
  void answer(NavigationRoute route) {
    _settle();
    _route(route);
  }

  /// Answers the request with a failure, as a route source throws [cause] at
  /// [stackTrace].
  ///
  /// Throws a [ScriptedAnswerError] where the request was answered already,
  /// and delivers nothing then: a request is answered once.
  void fail(Object cause, [StackTrace? stackTrace]) {
    _settle();
    _failure(cause, stackTrace);
  }

  /// Marks the request abandoned by a stop or a close.
  @internal
  void abandon() {
    _isAbandoned = true;
  }

  void _settle() {
    if (_isAnswered) {
      throw ScriptedAnswerError(
        'ScriptedRouteRequest: the request for $request was answered already; '
        'answer each once.',
      );
    }
    _isAnswered = true;
  }

  @override
  String toString() =>
      'ScriptedRouteRequest($request, answered: $_isAnswered, '
      'abandoned: $_isAbandoned)';
}
