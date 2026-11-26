/// A unit a gradient is stated in: the two a reader's slope preference names,
/// [degrees] and [percentage], spelled as that preference's values, and the
/// bare [ratio] of the rise over the run, which is what geometry measures.
enum SlopeUnit {
  /// The angle of the ground from the horizontal, in degrees.
  degrees('degrees'),

  /// The grade: the ratio in hundredths, so forty-five degrees is a hundred
  /// percent.
  percentage('percentage'),

  /// The rise over the run.
  ratio('ratio');

  const SlopeUnit(this.id);

  /// The contract's unit id, as `geo/units-slope.json` spells it.
  final String id;
}
