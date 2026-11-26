import 'dart:math' as math;

import '../../errors/contracts/mountaya_exception.dart';
import '../../retry/rules/backoff_delay.dart';
import '../../retry/rules/longest_wait.dart';
import '../contracts/event_stream_rules.dart';
import '../contracts/reconnect_count.dart';

/// Counts one more open without progress, which failed with [failure], or closed where it is
/// `null`, and ended at [now] on the client's clock, and returns the count after it with the wait
/// before the next open, or with `null` where the reader stops instead
/// (`transport.events.reconnect`).
///
/// An open answered 503, on a stream whose rules hold such opens to time, stops the reader where it
/// comes `maxUnavailable` or more after the first of them; it is not counted among the reopens, and
/// an open that failed otherwise in between neither restarts that time nor counts toward it. Every
/// other open stops the reader where the opens without progress, but those answered 503, outnumber
/// the stream's reopens. Either way the ceiling doubles with every open. [draw] is a uniform draw
/// from 0 to 1, taken before every wait, and a wait the answer names is lengthened by its draw no
/// further than [longestWait].
(ReconnectCount, Duration?) nextReconnect({
  required MountayaException? failure,
  required ReconnectCount count,
  required DateTime now,
  required EventStreamRules rules,
  required double draw,
}) {
  final opens = count.opens + 1;
  final maxUnavailable = rules.maxUnavailable;
  final ReconnectCount counted;
  if (maxUnavailable != null &&
      failure is ApiException &&
      failure.status == 503) {
    final first = count.firstUnavailable ?? now;
    counted = ReconnectCount(
      opens: opens,
      unavailableOpens: count.unavailableOpens + 1,
      firstUnavailable: first,
    );
    if (now.difference(first) >= maxUnavailable) return (counted, null);
  } else {
    counted = ReconnectCount(
      opens: opens,
      unavailableOpens: count.unavailableOpens,
      firstUnavailable: count.firstUnavailable,
    );
    final maxReopens = rules.maxReopens;
    if (maxReopens != null && opens - count.unavailableOpens > maxReopens) {
      return (counted, null);
    }
  }
  final named = namedReconnectWait(failure);
  if (named != null) {
    return (
      counted,
      lengthenedWait(
        named,
        Duration(
          microseconds: (draw * retryAfterJitter.inMicroseconds).round(),
        ),
      ),
    );
  }
  return (counted, drawnReconnectWait(opens, rules, draw));
}

/// Returns the schedule's wait after [withoutProgress] opens in a row made none: a uniform draw
/// from zero to a ceiling that starts at the stream's base, doubles per open and stops growing at
/// its most.
Duration drawnReconnectWait(
  int withoutProgress,
  EventStreamRules rules,
  double draw,
) {
  final base = rules.baseWait.inMicroseconds.toDouble();
  final max = rules.maxWait.inMicroseconds.toDouble();
  final grown = base * math.pow(2, math.max(withoutProgress, 1) - 1);
  return Duration(microseconds: (draw * math.min(max, grown)).round());
}

/// Returns the wait a failed open's answer names: the whole seconds a 429's or a 503's
/// `Retry-After` states, 0 included, and `null` for any other failure and one that names none.
Duration? namedReconnectWait(MountayaException? failure) {
  if (failure is! ApiException) return null;
  return failure.status == 429 || failure.status == 503
      ? failure.retryAfter
      : null;
}
