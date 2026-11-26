import 'dart:async';

import '../../abort/contracts/abort_signal.dart';

/// Waits [delay] before a repeated attempt, and settles at once when [signal] aborts
/// (`transport.retry.interruptible`).
///
/// The wait races a `Timer` against the signal, so an abort settles during the delay rather than
/// after it, which is the moment a caller is most likely to be watching. A signal already aborted
/// when the wait begins settles without arming a timer at all, and so does a wait of zero. Either
/// way the signal's own reason is what is thrown, never one of this SDK's.
Future<void> waitBeforeRetry(Duration delay, AbortSignal? signal) {
  if (signal != null && signal.isAborted) {
    return Future<void>.error(signal.reason ?? StateError('aborted'));
  }
  final waited = Completer<void>();
  void Function() removeAbort = () {};
  final timer = Timer(delay, () {
    removeAbort();
    if (!waited.isCompleted) waited.complete();
  });
  if (signal != null) {
    removeAbort = onAbort(signal, () {
      timer.cancel();
      if (!waited.isCompleted) {
        waited.completeError(
          signal.reason ?? StateError('aborted'),
          StackTrace.current,
        );
      }
    });
  }
  return waited.future;
}
