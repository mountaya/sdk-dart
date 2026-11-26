import 'dart:math' as math;

import '../contracts/elevation_point.dart';
import 'elevation_at.dart';

/// The lowest and the highest altitude, in that order, the curve of [points]
/// reaches between the distances [from] and [to], `from` at or before `to`.
///
/// It reads the samples the stretch holds and the curve at its two ends, so a
/// stretch shorter than the gap between two samples still has the band between
/// its ends. Only the part of the stretch the samples reach is read. Where two
/// lines meet at an end of the stretch, the band holds the sample of the line
/// the stretch is on. `null` for no sample, and for a stretch that lies wholly
/// before the first sample or past the last.
(double, double)? altitudeBand(
  List<ElevationPoint> points,
  double from,
  double to,
) {
  if (points.isEmpty) return null;
  final low = math.max(from, points.first.distance);
  final high = math.min(to, points.last.distance);
  final start = startElevationAt(points, low);
  final end = elevationAt(points, high);
  if (!(high >= low) || start == null || end == null) return null;
  final setsOutFrom = startIndexAt(points, low);
  final firstHeld = setsOutFrom < 0
      ? firstIndexAtOrPast(points, low)
      : setsOutFrom;
  final lastHeld = firstIndexAtOrPast(points, high);
  var lowest = math.min(start, end);
  var highest = math.max(start, end);
  for (
    var index = firstHeld;
    index <= lastHeld && index < points.length;
    index++
  ) {
    final point = points[index];
    if (point.distance > high) break;
    lowest = math.min(lowest, point.elevation);
    highest = math.max(highest, point.elevation);
  }
  return (lowest, highest);
}
