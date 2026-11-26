import '../../units/contracts/slope_unit.dart';
import '../../units/contracts/unit_slope.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_slope.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';

/// An angle's pattern: the degree sign follows the number in every language,
/// the narrow `degree` pattern `geo/unit-formatting.json` states for each of
/// the seven.
const String _degreesPattern = '{0}°';

/// A slope of [degrees] stated for the reader [units] describes, as an angle
/// or as a percentage grade as its `slope` asks, to the whole unit
/// (`geo.profile.unit-formatting`): 12.5° is `13°`, or `22%` as a grade.
///
/// A grade is `tan(θ) × 100`, never θ, so 45° is `100%`. A descent keeps its
/// sign, `-22%`, and a slope that rounds to zero is level to the precision
/// stated and takes none, `0°`. The degree sign is the same in every language;
/// a percentage takes the language's own pattern. The empty string for a
/// slope that is missing or no finite number. Any slope unit other than
/// `percentage` reads as degrees.
String formatSlope(double? degrees, UnitPreferences units) {
  if (degrees == null || !degrees.isFinite) return '';
  if (units.slope == UnitSlope.percentage) {
    final patterns = unitPatterns(units.language);
    return formatMeasurement(
      convertSlope(degrees, SlopeUnit.degrees, SlopeUnit.percentage),
      0,
      patterns.percent,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(degrees, 0, _degreesPattern, units.language);
}
