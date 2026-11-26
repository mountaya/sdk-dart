import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/wait_before_retry.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';

/// `transport.retry.interruptible`: the wait between two attempts, raced against the case's signal
/// on fake time.
///
/// `before` aborts the signal before the wait, `during` halfway through it, `never` not at all, and
/// `none` gives no signal.
void main() {
  conformance('transport.retry.interruptible', (c) {
    final input = c.inputMap;
    final delay = Duration(milliseconds: (input['delayMs'] as num).toInt());
    final abort = input['abort'] as String;
    final reason = Exception('${c.name}: the caller\'s own reason');
    final answer = onFakeTime((async) {
      final signal = abort == 'none' ? null : AbortSignal();
      if (abort == 'before') signal?.abort(reason);
      if (abort == 'during') {
        async.run((_) {
          unawaited(
            Future<void>.delayed(delay ~/ 2, () => signal?.abort(reason)),
          );
        });
      }
      final settled = follow(async, waitBeforeRetry(delay, signal));
      final at = settled.at;
      if (!settled.done || at == null) {
        throw StateError('the wait never settled');
      }
      return {
        'outcome': settled.error == null ? 'resolved' : 'rejected',
        'reasonIsAbortReason': identical(settled.error, reason),
        'settledBeforeDelayElapsed': at < delay,
      };
    });
    expectAgrees(answer, c.expect);
  });
}
