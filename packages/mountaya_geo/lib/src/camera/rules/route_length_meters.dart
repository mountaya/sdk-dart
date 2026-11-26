import 'cumulative_meters.dart';

/// The length of [line] in meters, the sum of the great-circle distances
/// between its vertices (`geo.camera.route-geometry`).
///
/// It is the last of its `cumulativeMeters`, and 0 for a line with no vertex.
/// A vertex that names no place is bridged, as `cumulativeMeters` reads it.
double routeLengthMeters(List<List<double>> line) {
  final cumulative = cumulativeMeters(line);
  return cumulative.isEmpty ? 0 : cumulative.last;
}
