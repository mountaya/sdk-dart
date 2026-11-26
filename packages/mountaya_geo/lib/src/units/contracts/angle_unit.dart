/// A unit an angle is stated in.
///
/// [degree] is ECMA-402's identifier; [radian] is the contract's own, since
/// ECMA-402 lists none for it.
enum AngleUnit {
  /// A three hundred and sixtieth of a turn.
  degree('degree'),

  /// The radian: a turn is two pi of them.
  radian('radian');

  const AngleUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
