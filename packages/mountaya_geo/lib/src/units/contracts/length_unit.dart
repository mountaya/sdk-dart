/// A unit a length is stated in, each spelled by its contract unit id, which
/// is the ECMA-402 identifier, so a length converted into one formats under
/// the same id.
enum LengthUnit {
  /// A hundredth of a meter.
  centimeter('centimeter'),

  /// The international foot, exactly 0.3048 m: twelve inches.
  foot('foot'),

  /// The international inch, exactly 2.54 cm.
  inch('inch'),

  /// A thousand meters.
  kilometer('kilometer'),

  /// The meter, the unit the wire carries every length in.
  meter('meter'),

  /// The international mile, exactly 1,609.344 m: 5,280 feet.
  mile('mile');

  const LengthUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
