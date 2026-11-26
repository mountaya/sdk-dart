/// A unit a proportion of a whole is stated in: the bare [ratio] a fraction is
/// computed as, where half reads 0.5, and the [percent] a reader reads, where
/// it reads 50.
///
/// A gradient takes a `SlopeUnit` instead: a grade in degrees is no proportion
/// of anything.
enum ProportionUnit {
  /// Hundredths of the whole, ECMA-402's `percent`.
  percent('percent'),

  /// The bare number, the whole being one.
  ratio('ratio');

  const ProportionUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
