import 'package:meta/meta.dart';

/// How many times a failed attempt is repeated, how long the waits between attempts may grow, and
/// how long a call may spend waiting in all (SPEC.md section 4).
///
/// The defaults are the contract's: two attempts after the first, a 500 ms base, a 30 s ceiling
/// and a 60 s wait budget. A client configures its own, and a call overrides its client's through
/// its `RequestOptions`. Which failures are repeated is the contract's and not a setting, and each
/// attempt has a budget of its own, the client's `timeout` or the call's, which is not the
/// policy's.
///
/// A negative count, wait or budget is refused with `ConfigurationException` before any request
/// carrying the policy leaves the process, rather than read later as a wait of zero.
@immutable
final class RetryPolicy {
  /// A policy of [maxRetries] repeats, each waiting a uniform draw below a ceiling that starts at
  /// [baseDelay], doubles with each attempt and stops growing at [maxDelay], every wait of a call
  /// out of [waitBudget].
  const RetryPolicy({
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
    this.waitBudget = const Duration(seconds: 60),
  });

  /// The contract's policy: two attempts after the first, from a 500 ms base up to a 30 s ceiling,
  /// every wait of a call out of one 60 s budget.
  static const RetryPolicy standard = RetryPolicy();

  /// How many attempts may follow the first.
  ///
  /// Zero repeats nothing but a 409 whose key is still in use, which asks whether the first
  /// attempt has finished and is counted against no ceiling.
  final int maxRetries;

  /// The ceiling of the first wait, which doubles with each attempt after it.
  final Duration baseDelay;

  /// The ceiling no wait's schedule grows past.
  ///
  /// A `Retry-After` the server sends is not held to it.
  final Duration maxDelay;

  /// How long the waits of one call may last together.
  ///
  /// A wait that does not fit what the waits before it left is not taken, and the attempt
  /// settles with the error its answer maps to.
  final Duration waitBudget;

  @override
  bool operator ==(Object other) =>
      other is RetryPolicy &&
      other.maxRetries == maxRetries &&
      other.baseDelay == baseDelay &&
      other.maxDelay == maxDelay &&
      other.waitBudget == waitBudget;

  @override
  int get hashCode => Object.hash(maxRetries, baseDelay, maxDelay, waitBudget);

  @override
  String toString() =>
      'RetryPolicy(maxRetries: $maxRetries, baseDelay: $baseDelay, '
      'maxDelay: $maxDelay, waitBudget: $waitBudget)';
}
