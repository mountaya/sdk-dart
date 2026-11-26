/// The sequential scale isochrone bands fill from, the nearest band palest,
/// so the eye goes to the dark edge, the limit of reach
/// (`geo.layers.isochrone-color`).
///
/// A band past the last stop takes the ramp again from the first, which is
/// visibly wrong rather than subtly so.
const List<String> isochroneRamp = [
  '#c5f6fa',
  '#99e9f2',
  '#66d9e8',
  '#3bc9db',
  '#22b8cf',
  '#15aabf',
];

/// The fill of the isochrone band at [index] of an answer, its place counted
/// from 0 (`geo.layers.isochrone-color`): [isochroneRamp]'s colour there, the
/// ramp taken again from its first stop past its last, so the seventh band
/// takes the first stop, and the first stop for an index below zero, which is
/// no place in an answer.
///
/// Keyed by the band's place, never its value, so three bands of a walk and
/// three of a drive look alike.
String isochroneColor(int index) =>
    index < 0 ? isochroneRamp[0] : isochroneRamp[index % isochroneRamp.length];
