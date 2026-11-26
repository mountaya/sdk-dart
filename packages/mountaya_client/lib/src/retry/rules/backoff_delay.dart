import 'dart:math' as math;

import '../contracts/retry_policy.dart';
import 'longest_wait.dart';

/// The most a `Retry-After` wait is lengthened by its draw.
const Duration retryAfterJitter = Duration(seconds: 1);

/// The least a repeat of a 409 whose key is still in use waits, whatever its answer names, so
/// that every repeat spends the budget that bounds it.
const Duration keyInUseMinimum = Duration(seconds: 1);

/// Returns how long to wait before repeating attempt number [attempt], counted from 0, or `null`
/// where that wait does not fit what the waits before it, [waited], left of [waitBudget]: such a
/// wait is not taken, and the attempt settles with the error its answer maps to.
///
/// A wait that ends exactly at the budget fits it.
///
/// The wait is [draw], a uniform fraction from 0 to 1, of a ceiling that starts at the policy's
/// `baseDelay`, doubles with each attempt and stops at its `maxDelay`: full jitter, so the clients
/// that failed in the same moment do not repeat in the same moment. [retryAfter] is the wait a
/// `Retry-After` named, already read, and it replaces the schedule outright, ceiling included, with
/// its seconds plus [draw] of [retryAfterJitter], held to [longestWait]. A wait shorter than
/// [minimum] is lengthened to it before it is held to what is left of the budget, [waitBudget]
/// less [waited], which no wait is added to, so no sum wraps past what a `Duration` holds.
Duration? backoffDelay({
  required int attempt,
  required double draw,
  required RetryPolicy policy,
  required Duration waitBudget,
  Duration? retryAfter,
  Duration waited = Duration.zero,
  Duration minimum = Duration.zero,
}) {
  final Duration wait;
  if (retryAfter != null) {
    wait = lengthenedWait(retryAfter, _fraction(retryAfterJitter, draw));
  } else {
    final base = policy.baseDelay.inMicroseconds.toDouble();
    final max = policy.maxDelay.inMicroseconds.toDouble();
    // Doubling past the ceiling only ever reaches the ceiling, and a zero base stays zero however
    // far it doubles, so neither the power nor the product needs to stay finite.
    final exponential = base <= 0 ? 0.0 : base * math.pow(2, attempt);
    wait = Duration(microseconds: (draw * math.min(exponential, max)).round());
  }
  final taken = wait < minimum ? minimum : wait;
  return taken <= waitBudget - waited ? taken : null;
}

Duration _fraction(Duration whole, double draw) =>
    Duration(microseconds: (draw * whole.inMicroseconds).round());
