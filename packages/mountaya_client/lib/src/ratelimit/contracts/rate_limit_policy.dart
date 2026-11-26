import 'package:meta/meta.dart';

/// One limit an answer was counted against: its quota and window from `RateLimit-Policy`, and
/// what is left of it and when it resets from `RateLimit`.
///
/// A name is the API's to add, so one this build has never seen is read like the others: `minute`,
/// `month`, `address`, `member`, `studio-embedded` and `share` today.
@immutable
final class RateLimitPolicy {
  /// A policy named [name] allowing [quota], each other figure `null` where the answer states none.
  const RateLimitPolicy({
    required this.name,
    required this.quota,
    this.window,
    this.remaining,
    this.reset,
  });

  /// The policy's name, such as `minute`.
  final String name;

  /// How much the window allows.
  final int quota;

  /// How long the window lasts.
  final Duration? window;

  /// What is left of the quota.
  final int? remaining;

  /// How long until the window resets.
  final Duration? reset;

  @override
  bool operator ==(Object other) =>
      other is RateLimitPolicy &&
      other.name == name &&
      other.quota == quota &&
      other.window == window &&
      other.remaining == remaining &&
      other.reset == reset;

  @override
  int get hashCode => Object.hash(name, quota, window, remaining, reset);

  @override
  String toString() =>
      'RateLimitPolicy($name, quota: $quota, window: $window, '
      'remaining: $remaining, reset: $reset)';
}
