import '../contracts/elevation_point.dart';

/// The altitude the curve of [points] stands at [distance] meters from the
/// itinerary's start, read on the straight line between the two samples
/// either side of it, the line a chart draws.
///
/// A distance that is a sample's own reads that sample, the first of those
/// standing there, short of the last sample's distance, which reads the last
/// sample; one before the first sample or past the last reads that end's
/// altitude. `null` for no sample, and for a distance that is not a number.
double? elevationAt(List<ElevationPoint> points, double distance) {
  if (points.isEmpty || distance.isNaN) return null;
  final first = points.first;
  final last = points.last;
  if (distance <= first.distance) return first.elevation;
  if (distance >= last.distance) return last.elevation;
  final index = firstIndexAtOrPast(points, distance);
  if (index <= 0 || index >= points.length) return null;
  final after = points[index];
  final before = points[index - 1];
  if (after.distance == distance) return after.elevation;
  final run = after.distance - before.distance;
  final ratio = run > 0 ? (distance - before.distance) / run : 0.0;
  return before.elevation + (after.elevation - before.elevation) * ratio;
}

/// The index of the first of [points] standing at or past [distance], or the
/// count of them where every one stands before it.
///
/// A distance that is not a number answers 0.
int firstIndexAtOrPast(List<ElevationPoint> points, double distance) {
  var low = 0;
  var high = points.length;
  while (low < high) {
    final middle = (low + high) >> 1;
    if (points[middle].distance < distance) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  return low;
}

/// The index of the sample a stretch starting at [distance] sets out from:
/// the last of [points] standing at that distance, or -1 where none stands
/// there and the start is read between two.
///
/// Where two lines meet, the earlier line's last sample and the later line's
/// first stand at one distance, at two places and two altitudes, and a stretch
/// starting there is on the later line.
int startIndexAt(List<ElevationPoint> points, double distance) {
  var index = firstIndexAtOrPast(points, distance);
  if (index >= points.length || points[index].distance != distance) return -1;
  while (index + 1 < points.length && points[index + 1].distance == distance) {
    index += 1;
  }
  return index;
}

/// The altitude a stretch starting at [distance] sets out from, as
/// [startIndexAt] reads it.
double? startElevationAt(List<ElevationPoint> points, double distance) {
  final index = startIndexAt(points, distance);
  if (index >= 0) return points[index].elevation;
  return elevationAt(points, distance);
}
