import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';

/// A relative humidity of [percent] stated for the reader [units] describes,
/// to the whole percent in the language's `percent` pattern
/// (`geo.profile.unit-formatting`): 54.6 is `55%` in English and `55 %` in
/// French.
///
/// A humidity reads no preference but the language, since no system states
/// it another way. The number is rounded half away from zero on its decimal
/// value, and one that rounds to zero is stated with no sign, `0 %` in
/// German. The empty string for a humidity that is missing or no finite
/// number.
String formatHumidity(double? percent, UnitPreferences units) {
  if (percent == null || !percent.isFinite) return '';
  final patterns = unitPatterns(units.language);
  return formatMeasurement(
    percent,
    0,
    patterns.percent,
    units.language,
    patterns: patterns,
  );
}
