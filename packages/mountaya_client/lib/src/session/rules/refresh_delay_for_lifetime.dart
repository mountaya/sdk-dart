import '../contracts/refresh_delay.dart';

/// The most a token's remaining life is shortened by, and the wait for a token whose expiry did not
/// parse.
const Duration refreshMargin = Duration(seconds: 60);

/// The shortest delay a timer is armed for.
///
/// A token whose delay falls under it is spent.
const Duration refreshFloor = Duration(seconds: 5);

/// The longest the schedule goes without reading the wall clock again.
const Duration longestRefreshHop = Duration(minutes: 10);

/// Returns when a freshly minted token is minted again, given its remaining [lifetime], or `null`
/// where its expiry did not parse (`transport.session.refresh`).
///
/// The margin is proportional and capped: the lifetime less the smaller of [refreshMargin] and half
/// the lifetime, so a short-lived token still gets headroom rather than a delay of zero. A delay
/// under [refreshFloor] is not armed, and a lifetime of zero or less is that case; the caller then
/// asks [refreshDelayAfterSpentTokens]. A lifetime that did not parse is not a lifetime of zero:
/// the token is usable and only its deadline is unknown, so it takes the flat margin.
RefreshDelay refreshDelayForLifetime(Duration? lifetime) {
  if (lifetime == null) return const RefreshDelay(refreshMargin, isArmed: true);
  final half = Duration(microseconds: lifetime.inMicroseconds ~/ 2);
  final shortened = refreshMargin < half ? refreshMargin : half;
  final delay = lifetime - shortened;
  return RefreshDelay(delay, isArmed: delay >= refreshFloor);
}

/// Returns when to mint again after [consecutive] tokens in a row arrived already spent, counted
/// from 1: each spent token waits twice as long as the one before it, from [refreshFloor] up to
/// [refreshMargin].
RefreshDelay refreshDelayAfterSpentTokens(int consecutive) {
  if (consecutive < 1) {
    throw ArgumentError.value(
      consecutive,
      'consecutive',
      'a count of spent tokens starts at 1',
    );
  }
  final doublings = consecutive - 1;
  // Thirty doublings of the floor are far past the margin, and the shift stays a small integer.
  if (doublings >= 30) return const RefreshDelay(refreshMargin, isArmed: true);
  final wait = refreshFloor * (1 << doublings);
  return RefreshDelay(
    wait < refreshMargin ? wait : refreshMargin,
    isArmed: true,
  );
}

/// Returns how long to wait before reading the wall clock again on the way to [deadline], given
/// that it now reads [now]; zero means the deadline has passed and the token is minted now.
///
/// The deadline is an instant, walked down in hops of at most [longestRefreshHop] that each re-read
/// the clock, so a device that slept through its timer mints on waking. A hop is not a mint.
Duration nextRefreshHop(DateTime deadline, DateTime now) {
  final left = deadline.difference(now);
  if (left <= Duration.zero) return Duration.zero;
  return left < longestRefreshHop ? left : longestRefreshHop;
}
