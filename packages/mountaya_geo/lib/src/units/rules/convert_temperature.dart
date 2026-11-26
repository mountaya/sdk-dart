import '../contracts/temperature_unit.dart';

/// The Fahrenheit reading of the Celsius zero.
const double _fahrenheitOffset = 32;

/// [value] converted from one temperature scale to the other
/// (`geo.units.convert`): a Fahrenheit reading is nine fifths of the Celsius
/// one plus 32, computed as a product by nine and a quotient by five rather
/// than through a rounded 1.8.
///
/// A value on its own scale is returned as it is.
double convertTemperature(
  double value,
  TemperatureUnit from,
  TemperatureUnit to,
) {
  if (from == to) return value;
  if (to == TemperatureUnit.fahrenheit) {
    return value * 9.0 / 5.0 + _fahrenheitOffset;
  }
  return (value - _fahrenheitOffset) * 5.0 / 9.0;
}
