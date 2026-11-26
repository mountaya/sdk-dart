/// A scale a temperature is read on, each spelled by its contract unit id, the
/// ECMA-402 identifier and the value of the reader's temperature preference.
enum TemperatureUnit {
  /// Degrees Celsius.
  celsius('celsius'),

  /// Degrees Fahrenheit: nine fifths of the Celsius reading, plus 32.
  fahrenheit('fahrenheit');

  const TemperatureUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
