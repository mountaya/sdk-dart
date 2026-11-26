import 'round_half_up.dart';

/// The hundredths a clock number carries its seconds in.
const double _hundredths = 100;

/// The seconds in a minute.
const double _secondsPerMinute = 60;

/// An `m.ss` clock number, the whole minutes plus the seconds over 100, read
/// back into decimal minutes (`geo.profile.pace-clock`): 13.2 is 13 minutes
/// 20 seconds, 13.333 minutes.
///
/// Its hundredths are read as whole seconds, rounded, and seconds past 59
/// carry into the minutes, since a numeric input steps in decimal: `13:55`
/// plus five seconds arrives as 13.6, fourteen minutes flat. `null` for a
/// value that is missing or no positive finite number.
double? paceClockNumberToMinutes(double? value) {
  if (value == null || !value.isFinite || value <= 0) return null;
  final minutes = value.floorToDouble();
  return minutes +
      roundHalfUp((value - minutes) * _hundredths) / _secondsPerMinute;
}
