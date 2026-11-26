import '../contracts/duration_split.dart';
import 'round_half_up.dart';

/// The seconds in a minute.
const double _secondsPerMinute = 60;

/// The minutes in an hour.
const int _minutesPerHour = 60;

/// A duration of [seconds] split into the whole hours and the minutes a
/// reader is shown (`geo.profile.split-duration`).
///
/// The total is rounded to whole minutes first, a half minute rounding up, and
/// then split, so a remainder that rounds to sixty is carried into the hours:
/// 7,170 s is 2 h 0 min, never 1 h 60 min. Hours are not carried into days, so
/// a day is 24 h. A duration under thirty seconds splits into no hours and no
/// minutes, a real duration too short to state in minutes, which a surface
/// renders as nothing. `null` for a missing, zero, negative or non-finite
/// duration, which is no duration at all.
DurationSplit? splitDuration(double? seconds) {
  if (seconds == null || !seconds.isFinite || seconds <= 0) return null;
  final minutes = roundHalfUp(seconds / _secondsPerMinute).toInt();
  return DurationSplit(
    hours: minutes ~/ _minutesPerHour,
    minutes: minutes % _minutesPerHour,
  );
}
