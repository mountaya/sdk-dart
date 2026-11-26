import 'round_half_up.dart';

/// The seconds in a minute.
const double _secondsPerMinute = 60;

/// The first count of seconds a double holds no longer to the second: 2^53.
const double _exactSecondsLimit = 9007199254740992;

/// A pace of [minutes], decimal minutes per unit of distance, written as the
/// `m:ss` clock a reader reads it in (`geo.profile.pace-clock`): 13.333
/// minutes is `13:20`.
///
/// The pace is rounded to whole seconds before it is split, so a remainder
/// never reads 60: 13.999 minutes is `14:00`. The minutes are never capped, so
/// a 1 km/h rate is `60:00` a kilometer. The clock is the pace's own notation,
/// the same in every language: the digits are Latin, and the seconds always
/// two of them. The empty string for a pace that is missing, no positive
/// finite number, or one that rounds to no second, since `0:00` states a pace
/// of no time at all, and for one of 2^53 seconds or more, which no longer
/// counts to the second.
String formatPaceClock(double? minutes) {
  final seconds = clockSeconds(minutes);
  if (seconds == null) return '';
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// The whole seconds a pace of [minutes] reads as, a half second up, or
/// `null` where it is missing, no positive finite number, rounds to no
/// second, or is so long that a double no longer counts it to the second.
int? clockSeconds(double? minutes) {
  if (minutes == null || !minutes.isFinite || minutes <= 0) return null;
  final seconds = roundHalfUp(minutes * _secondsPerMinute);
  return seconds > 0 && seconds < _exactSecondsLimit ? seconds.toInt() : null;
}
