import '../../units/contracts/speed_unit.dart';
import '../../units/contracts/unit_pace.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_speed.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';
import 'format_pace_clock.dart';

/// The places a rate is stated to.
const int _rateFractionDigits = 1;

/// A travel rate of [kmh], kilometers per hour as the wire carries every
/// rate, stated for the reader [units] describes
/// (`geo.profile.unit-formatting`): its `length` picks the system and its
/// `pace` the form.
///
/// Per time, it is a rate to one decimal, `4.5 km/h`, or `2,8 mi/h` for a
/// French reader of miles. Per distance, it is the reciprocal as the pace
/// clock `formatPaceClock` writes it, the seconds rounded before the split,
/// `13:20 min/km` or `21:27 min/mi`. A rate that rounds to zero is stated with
/// no sign, `0 km/h`. The empty string for a rate that is missing or no finite
/// number, and per distance for one of zero or less, which has no reciprocal a
/// reader can read. A pace form other than `per-distance` reads as per time.
String formatSpeed(double? kmh, UnitPreferences units) {
  if (kmh == null || !kmh.isFinite) return '';
  final patterns = unitPatterns(units.language);
  final imperial = isImperial(units.length);
  if (units.pace == UnitPace.perDistance) {
    if (kmh <= 0) return '';
    final clock = formatPaceClock(
      convertSpeed(
        kmh,
        SpeedUnit.kilometerPerHour,
        imperial ? SpeedUnit.minutePerMile : SpeedUnit.minutePerKilometer,
      ),
    );
    if (clock.isEmpty) return '';
    return (imperial ? patterns.minutePerMile : patterns.minutePerKilometer)
        .replaceAll(numberPlaceholder, clock);
  }
  if (imperial) {
    return formatMeasurement(
      convertSpeed(kmh, SpeedUnit.kilometerPerHour, SpeedUnit.milePerHour),
      _rateFractionDigits,
      patterns.milePerHour,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(
    kmh,
    _rateFractionDigits,
    patterns.kilometerPerHour,
    units.language,
    patterns: patterns,
  );
}
