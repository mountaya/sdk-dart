import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';
import '../contracts/distance_tick.dart';

/// A stop of a distance axis, [tick], stated for the reader [units] describes
/// (`distanceTicks`): its value in kilometers or miles, as its `length` asks,
/// with the fraction digits the stop needs.
///
/// The fraction digits are kept even where they are zeros, so neighbouring
/// stops read as different numbers, `0.5 km` beside `1.0 km`, and a whole step
/// reads whole, `5 km`. The number is written by `package:intl` and set in the
/// language's own pattern.
String formatDistanceTick(DistanceTick tick, UnitPreferences units) {
  final patterns = unitPatterns(units.language);
  return formatMeasurement(
    tick.value,
    tick.fractionDigits,
    isImperial(units.length) ? patterns.mile : patterns.kilometer,
    units.language,
    patterns: patterns,
    minimumFractionDigits: tick.fractionDigits,
  );
}
