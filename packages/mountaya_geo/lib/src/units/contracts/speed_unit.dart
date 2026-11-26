/// A unit a travel rate is stated in: a rate, a distance per time, or a pace,
/// a time per distance and the reciprocal of a rate.
///
/// Each is spelled by its contract unit id, the ECMA-402 identifier, and the
/// wire carries every rate in [kilometerPerHour].
enum SpeedUnit {
  /// Kilometers per hour, a rate.
  kilometerPerHour('kilometer-per-hour'),

  /// Meters per second, a rate.
  meterPerSecond('meter-per-second'),

  /// Miles per hour, a rate.
  milePerHour('mile-per-hour'),

  /// Minutes per kilometer, a pace in decimal minutes.
  minutePerKilometer('minute-per-kilometer'),

  /// Minutes per mile, a pace in decimal minutes.
  minutePerMile('minute-per-mile');

  const SpeedUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
