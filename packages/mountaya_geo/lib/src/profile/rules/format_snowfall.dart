import '../../units/contracts/length_unit.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_length.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';

/// The places a snowfall is stated to in inches.
const int _inchFractionDigits = 1;

/// A snowfall, or a depth of snow, of [centimeters] stated for the reader
/// [units] describes, as its `length` asks (`geo.profile.unit-formatting`):
/// whole centimeters in the metric system, 35 cm, and inches to one decimal
/// in the imperial, `13.8 in`, a trailing zero dropped, so 25.4 cm is
/// `10 in`.
///
/// The inch is exactly 2.54 cm. The number is rounded half away from zero on
/// its decimal value, written with the reader's digits and decimal mark, and
/// set in the language's own pattern, `13,8 po` in French. The empty string
/// for a snowfall that is missing or no finite number.
String formatSnowfall(double? centimeters, UnitPreferences units) {
  if (centimeters == null || !centimeters.isFinite) return '';
  final patterns = unitPatterns(units.language);
  if (isImperial(units.length)) {
    return formatMeasurement(
      convertLength(centimeters, LengthUnit.centimeter, LengthUnit.inch),
      _inchFractionDigits,
      patterns.inch,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(
    centimeters,
    0,
    patterns.centimeter,
    units.language,
    patterns: patterns,
  );
}
