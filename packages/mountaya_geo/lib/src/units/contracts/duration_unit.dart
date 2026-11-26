/// A unit a duration is stated in, each spelled by its contract unit id, the
/// ECMA-402 identifier.
///
/// Each holds a fixed number of milliseconds, which a month and a year do not,
/// so neither is one.
enum DurationUnit {
  /// A day of exactly 86,400 seconds.
  day('day'),

  /// An hour, 3,600 seconds.
  hour('hour'),

  /// A thousandth of a second.
  millisecond('millisecond'),

  /// A minute, 60 seconds.
  minute('minute'),

  /// A second, the SI's base unit of time.
  second('second');

  const DurationUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
