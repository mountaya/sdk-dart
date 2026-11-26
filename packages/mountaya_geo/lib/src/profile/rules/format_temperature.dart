import '../../units/contracts/temperature_unit.dart';
import '../../units/contracts/unit_temperature.dart';
import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/convert_temperature.dart';
import '../../units/rules/format_measurement.dart';
import '../../units/rules/unit_patterns.dart';

/// A temperature of [celsius], degrees Celsius, stated for the reader [units]
/// describes, in the scale its `temperature` asks, to the whole degree
/// (`geo.profile.unit-formatting`): 4 °C is `4°C`, or `39°F`.
///
/// It reads `temperature` alone and never `length`, so an imperial reader who
/// stored Celsius is shown Celsius, `4 °C` for a French one. A temperature
/// that rounds to zero is stated with no sign, `0°C`. The empty string for a
/// temperature that is missing or no finite number. Any scale other than
/// `fahrenheit` reads as Celsius.
String formatTemperature(double? celsius, UnitPreferences units) {
  if (celsius == null || !celsius.isFinite) return '';
  final patterns = unitPatterns(units.language);
  if (units.temperature == UnitTemperature.fahrenheit) {
    return formatMeasurement(
      convertTemperature(
        celsius,
        TemperatureUnit.celsius,
        TemperatureUnit.fahrenheit,
      ),
      0,
      patterns.fahrenheit,
      units.language,
      patterns: patterns,
    );
  }
  return formatMeasurement(
    celsius,
    0,
    patterns.celsius,
    units.language,
    patterns: patterns,
  );
}
