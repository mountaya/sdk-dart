import '../contracts/length_unit.dart';
import '../contracts/unit_preferences.dart';
import 'convert_length.dart';
import 'format_measurement.dart';
import 'unit_patterns.dart';

/// An elevation or a height gain of [meters] stated for the reader [units]
/// describes, in meters or in feet as its `length` asks, to the whole unit:
/// 1,531 m is `1,531 m` and `5,023 ft` in English.
///
/// Whole numbers, because a terrain sample is not accurate to a decimeter. The
/// number is rounded half away from zero on its decimal value, and one that
/// rounds to zero is stated with no sign, `0 m`. The empty string for a value
/// that is missing or no finite number.
String formatElevation(double? meters, UnitPreferences units) {
  if (meters == null || !meters.isFinite) return '';
  final patterns = unitPatterns(units.language);
  if (isImperial(units.length)) {
    return formatMeasurement(
      convertLength(meters, LengthUnit.meter, LengthUnit.foot),
      0,
      patterns.foot,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(
    meters,
    0,
    patterns.meter,
    units.language,
    patterns: patterns,
  );
}
