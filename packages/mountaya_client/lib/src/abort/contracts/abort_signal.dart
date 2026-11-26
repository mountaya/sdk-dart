import 'dart:async';

import 'package:meta/meta.dart';

import 'aborted_exception.dart';

/// The signal that withdraws a call (SPEC.md section 4): one object shaped like the cancel tokens
/// Dart developers already know.
///
/// A call aborted before it starts arms no timer and sends nothing; an abort during a request aborts
/// it; an abort during a wait between two attempts settles at once. The call settles by throwing the
/// signal's own [reason], never wrapped and never a class of the error ladder, since a caller's
/// cancellation is not a failure of the API. A `Stream` the client returns, a walk or an event
/// stream, ends with the signal's reason, and is also cancelled by cancelling its subscription;
/// however it ends, it lets the signal go.
///
/// ```dart
/// final signal = AbortSignal();
/// final answer = client.send(..., options: RequestOptions(signal: signal));
/// signal.abort();
/// ```
final class AbortSignal {
  /// A signal that has not aborted, which [abort] aborts.
  AbortSignal();

  /// A signal that aborts once [duration] has passed, with a [TimeoutException] as its reason.
  ///
  /// The timer is armed on the zone the signal is built in, so a test driving time with
  /// `fake_async` drives it too.
  factory AbortSignal.timeout(Duration duration) {
    final signal = AbortSignal();
    final timer = Timer(duration, () {
      signal._settle(
        TimeoutException('The call ran past its deadline.', duration),
        isCancellation: false,
      );
    });
    signal._onAbort(timer.cancel);
    return signal;
  }

  /// A signal that aborts as soon as any of [signals] aborts, with that signal's reason.
  ///
  /// A signal among them already aborted makes this one aborted at once. Once this one aborts,
  /// however it aborts, it lets every one of [signals] go, so none of them holds it any longer.
  factory AbortSignal.any(Iterable<AbortSignal> signals) =>
      combineAbortSignals(signals).signal;

  /// A signal that aborts when [future] completes: with an [AbortedException] where it completes
  /// with a value, and with its error where it fails.
  factory AbortSignal.fromFuture(Future<void> future) {
    final signal = AbortSignal();
    unawaited(
      future.then<void>(
        (_) => signal.abort(),
        onError: (Object error) => signal._settle(error, isCancellation: false),
      ),
    );
    return signal;
  }

  final Completer<Object> _aborted = Completer<Object>();
  final List<void Function()> _listeners = [];
  Object? _reason;

  /// Whether the signal has aborted, read synchronously.
  bool get isAborted => _reason != null;

  /// What the call settles with once the signal has aborted, or `null` before it has.
  Object? get reason => _reason;

  /// A future that completes with the [reason] when the signal aborts, and never before.
  Future<Object> get whenAborted => _aborted.future;

  /// Aborts the signal with [reason], or with an [AbortedException] where it names none.
  ///
  /// A second abort changes nothing: the first reason stands. The reason is marked as a caller's
  /// cancellation, so a session engine handed it back by a mint tells it from a failure, unless it
  /// is a number, a string, a boolean or a record, which Dart cannot mark.
  void abort([Object? reason]) =>
      _settle(reason ?? const AbortedException(), isCancellation: true);

  /// Aborts the signal with [reason], marking it a caller's cancellation where [isCancellation]
  /// holds: an [abort] does, and a deadline, a future's failure or another signal's reason handed on
  /// does not.
  void _settle(Object reason, {required bool isCancellation}) {
    if (_reason != null) return;
    if (isCancellation) _markCancellation(reason);
    _reason = reason;
    _aborted.complete(reason);
    final listeners = List.of(_listeners);
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  /// Throws the [reason] where the signal has aborted, with the stack trace of the caller.
  void throwIfAborted() {
    if (_reason case final reason?) {
      Error.throwWithStackTrace(reason, StackTrace.current);
    }
  }

  /// Runs [listener] synchronously as the signal aborts, or at once where it already has, and
  /// returns what removes it.
  void Function() _onAbort(void Function() listener) {
    if (isAborted) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }
}

/// Runs [listener] synchronously as [signal] aborts, or at once where it already has, and returns
/// the function that removes it.
///
/// The transport reads a signal through this, so an abort reaches a request in the same turn it
/// is made.
@internal
void Function() onAbort(AbortSignal signal, void Function() listener) =>
    signal._onAbort(listener);

/// Aborts [signal] with [reason], marking nothing: a reason of the client's own, such as an
/// attempt's spent budget, or one another signal aborted with, handed on as it was marked or not.
@internal
void abortHandingOn(AbortSignal signal, Object reason) =>
    signal._settle(reason, isCancellation: false);

/// Returns a signal that aborts as soon as any of [signals] aborts, with that signal's reason, and
/// the function that lets every one of [signals] go.
///
/// The signal lets them go itself once it aborts, however it aborts. The function is for a user
/// done with the signal before then, as a walk is once it ends: a caller's signal may outlive the
/// call it was handed to by far, and one combined into many calls would otherwise hold each of them
/// until it aborts.
@internal
({AbortSignal signal, void Function() release}) combineAbortSignals(
  Iterable<AbortSignal> signals,
) {
  final combined = AbortSignal();
  final sources = List.of(signals);
  for (final source in sources) {
    if (source.reason case final reason?) {
      // Handed on as it is: the source marked it where a caller aborted with it.
      combined._settle(reason, isCancellation: false);
      return (signal: combined, release: () {});
    }
  }
  final removers = [
    for (final source in sources)
      source._onAbort(() {
        if (source.reason case final reason?) {
          combined._settle(reason, isCancellation: false);
        }
      }),
  ];
  void release() {
    final removing = List.of(removers);
    removers.clear();
    for (final remove in removing) {
      remove();
    }
  }

  combined._onAbort(release);
  return (signal: combined, release: release);
}

/// The reasons of their own callers aborted an [AbortSignal] with, each marked as the signal
/// aborts, weakly: a mint that throws one back is a cancellation, where the same kind of object
/// thrown otherwise is a failure.
final Expando<bool> _cancellations = Expando<bool>('cancellations');

/// Marks [reason] a caller's cancellation, where Dart can mark it: a number, a string, a boolean
/// and a record cannot be.
void _markCancellation(Object reason) {
  if (reason is num || reason is String || reason is bool || reason is Record) {
    return;
  }
  _cancellations[reason] = true;
}

/// Whether [failure], what a call or a mint settled with, is a caller's cancellation rather than a
/// failure: the [AbortedException] an abort naming no reason settles with, or a reason of its own a
/// caller aborted an [AbortSignal] with.
///
/// A [TimeoutException] never is, whoever aborted with it: a call that ran past a deadline failed.
@internal
bool isAbortCancellation(Object failure) {
  if (failure is TimeoutException) return false;
  if (failure is AbortedException) return true;
  if (failure is num || failure is String || failure is bool) return false;
  if (failure is Record) return false;
  return _cancellations[failure] ?? false;
}

/// How many listeners [signal] holds, which a test reads to hold a call, a walk or a stream to
/// letting its caller's signal go once it is done with it.
@visibleForTesting
int abortListenerCount(AbortSignal signal) => signal._listeners.length;
