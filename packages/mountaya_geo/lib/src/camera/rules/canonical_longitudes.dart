/// The longitude of the antimeridian, half a turn from the prime meridian.
const double _longitudeLimit = 180;

/// The degrees of one turn.
const double _degreesPerTurn = 360;

/// The west and east edges of a box, [west] at or west of [east], in the form
/// every box of Geo takes, as `[west, east]`.
///
/// The west edge is brought within [-180, 180] by whole turns and the east
/// edge moved by the same turns, past 180 where the box crosses the
/// antimeridian; a west edge already within [-180, 180] keeps its digits, 180
/// included. A box a turn or more wide covers every longitude and is the whole
/// world, `[-180, 180]`, and so is one with its west edge at the western
/// infinity or its east edge at the eastern one. An edge that is `NaN`, both
/// edges at one infinity, and edges handed east first with one at an infinity
/// place the box at no longitude, and both edges answer `NaN`.
List<double> canonicalLongitudes(double west, double east) {
  final span = east - west;
  if (span >= _degreesPerTurn) return const [-_longitudeLimit, _longitudeLimit];
  if (span.isNaN || span == double.negativeInfinity) {
    return const [double.nan, double.nan];
  }
  // Both edges are finite here. The whole turns that bring the west edge
  // within [-180, 180], and none for one already there.
  final outsideOneWorld = west < -_longitudeLimit || west > _longitudeLimit;
  final turns = outsideOneWorld
      ? ((west + _longitudeLimit) / _degreesPerTurn).floorToDouble()
      : 0.0;
  return [west - turns * _degreesPerTurn, east - turns * _degreesPerTurn];
}
