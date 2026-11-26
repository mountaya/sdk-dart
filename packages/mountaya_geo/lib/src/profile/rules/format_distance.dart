import '../../units/contracts/length_unit.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_length.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';

/// The places a distance is stated to.
const int _distanceFractionDigits = 1;

/// A distance of [meters] stated for the reader [units] describes, in
/// kilometers or in miles as its `length` asks, to one decimal
/// (`geo.profile.unit-formatting`): 850 m is `0.9 km` and `0.5 mi` in
/// English, and 24,300 m is `24.3 km`.
///
/// One decimal, because an itinerary's length is a planning figure. The
/// number is rounded half away from zero on its decimal value, written with
/// the reader's digits and decimal mark, and set in the language's own
/// pattern. The empty string for a distance that is missing or no finite
/// number, so a caller renders the answer as it is.
String formatDistance(double? meters, UnitPreferences units) {
  if (meters == null || !meters.isFinite) return '';
  final patterns = unitPatterns(units.language);
  final imperial = isImperial(units.length);
  return formatMeasurement(
    convertLength(
      meters,
      LengthUnit.meter,
      imperial ? LengthUnit.mile : LengthUnit.kilometer,
    ),
    _distanceFractionDigits,
    imperial ? patterns.mile : patterns.kilometer,
    units.language,
    patterns: patterns,
  );
}
