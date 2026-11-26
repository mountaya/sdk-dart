import 'format_pace_clock.dart';

/// The hundredths a clock number carries its seconds in.
const double _hundredths = 100;

/// A pace of [minutes], decimal minutes, written as the `m.ss` number a
/// clock-separated numeric input carries (`geo.profile.pace-clock`): the whole
/// minutes plus the seconds over 100, so 13.333 minutes, the clock `13:20`, is
/// 13.2.
///
/// The seconds are the ones `formatPaceClock` states, rounded before the
/// split, so 13.999 minutes is 14. The number is positional, never linear:
/// 13.2 is thirteen minutes twenty, not thirteen and a fifth, so it never
/// leaves the input it is shown in. `null` where `formatPaceClock` states
/// nothing.
double? paceMinutesToClockNumber(double? minutes) {
  final seconds = clockSeconds(minutes);
  if (seconds == null) return null;
  return (seconds ~/ 60).toDouble() + (seconds % 60).toDouble() / _hundredths;
}
