/// The box a collection is framed on: the `bbox` its tile specification
/// states, [bbox], read in the form every other box of Geo takes
/// (`geo.camera.content-bounds`).
///
/// The Tile API writes a box across the antimeridian as RFC 7946 writes one,
/// its west edge east of its east one, `[179.8, -17, -179.9, -16]`; such a box
/// is read as `[west, south, east + 360, north]`, `[179.8, -17, 180.1, -16]`,
/// 0.3 degrees wide, as `boundsOf` frames one. Any other box is answered as
/// written. `null` where the specification states no box, which frames
/// nothing, and where the box it states is not four numbers.
List<double>? specificationBounds(List<double>? bbox) {
  if (bbox case [final west, final south, final east, final north]) {
    return west > east ? [west, south, east + 360, north] : bbox;
  }
  return null;
}
