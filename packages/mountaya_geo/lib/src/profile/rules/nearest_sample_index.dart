import '../contracts/elevation_point.dart';

/// The place in a series of the sample of [points] nearest [distance] meters
/// from the itinerary's start, found by halving (`geo.profile.scrub-grid`).
///
/// It is the earlier of two standing equally near, so a scrub that lands
/// exactly between two resolves the same way every time, and the first or the
/// last for a distance before or past them. `null` for a series with no
/// sample.
int? nearestSampleIndex(List<ElevationPoint> points, double distance) {
  if (points.isEmpty) return null;
  var low = 0;
  var high = points.length - 1;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (points[middle].distance < distance) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  final before = low > 0 ? low - 1 : 0;
  final afterGap = (points[low].distance - distance).abs();
  final beforeGap = (points[before].distance - distance).abs();
  return beforeGap <= afterGap ? before : low;
}
