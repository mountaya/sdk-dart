/// Whether a pan lock with [edges], `[west, south, east, north]` in degrees
/// as it is about to be handed to a renderer, is refused before it reaches
/// it: whether it encloses no area (`geo.camera.max-bounds-refusal`).
///
/// A renderer divides the canvas by a lock's width and height, and fails on
/// one that measures nothing. A lock is refused where its west and east edges
/// are a whole number of turns apart, none included, so that they fall on one
/// meridian; where its south and north edges are one parallel; and where an
/// edge is at no finite coordinate. A lock that is not four numbers encloses
/// no area either. An east edge west of the west edge is a lock across the
/// antimeridian, and is not refused for it.
bool refusesMaxBounds(List<double> edges) {
  if (edges.length != 4 || edges.any((edge) => !edge.isFinite)) return true;
  final [west, south, east, north] = edges;
  return (east - west).remainder(360) == 0 || south == north;
}
