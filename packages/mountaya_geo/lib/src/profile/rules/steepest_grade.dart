import 'dart:math' as math;

import '../../units/contracts/slope_unit.dart';
import '../../units/rules/convert_slope.dart';
import '../contracts/elevation_point.dart';
import 'elevation_at.dart';
import 'profile_totals.dart';

/// The steepest ascending [gradeWindowMeters] of the stretch of [points]
/// between the distances [from] and [to], `from` at or before `to`, in
/// degrees, never under 0.
///
/// Every run measured is the window's full width, each end read on the curve
/// between the two samples either side of it, so two samples closer together
/// than the noise they carry never set the figure. The curve is straight
/// between samples, so the steepest run starts or ends on a sample or at an
/// end of the stretch, and those are the runs measured, in two forward passes.
/// A stretch shorter than the window is measured end to end. Where two lines
/// meet at an end of the stretch, a run reads the line the stretch is on.
///
/// `null` for no sample, and for a stretch that holds no length of the curve.
double? steepestGrade(List<ElevationPoint> points, double from, double to) {
  if (points.isEmpty) return null;
  final low = math.max(from, points.first.distance);
  final high = math.min(to, points.last.distance);
  final lowest = startElevationAt(points, low);
  final highest = elevationAt(points, high);
  if (!(high > low) || lowest == null || highest == null) return null;

  final run = math.min(high - low, gradeWindowMeters);
  final inside = firstIndexAtOrPast(points, low);

  // The runs that start at the stretch's own start and at each sample. One
  // that reaches the stretch's end reads the end's own altitude.
  final ahead = _CurveCursor(points, inside - 1);
  double aheadAt(double distance) =>
      distance >= high ? highest : ahead.at(distance);
  var rise = aheadAt(low + run) - lowest;
  for (var index = inside; index < points.length; index++) {
    final point = points[index];
    if (point.distance > high - run) break;
    if (point.distance > low) {
      rise = math.max(rise, aheadAt(point.distance + run) - point.elevation);
    }
  }

  // The runs that end at each sample and at the stretch's own end.
  final behind = _CurveCursor(points, inside - 1);
  for (var index = inside; index < points.length; index++) {
    final point = points[index];
    if (point.distance >= high) break;
    if (point.distance >= low + run) {
      rise = math.max(rise, point.elevation - behind.at(point.distance - run));
    }
  }
  rise = math.max(rise, highest - behind.at(high - run));

  return math.max(
    0.0,
    convertSlope(rise / run, SlopeUnit.ratio, SlopeUnit.degrees),
  );
}

/// A cursor over the curve of a series, read at distances asked in ascending
/// order in one pass over the samples: it only moves forward, from where it
/// starts.
///
/// A distance before the sample it stands on reads that sample's altitude.
final class _CurveCursor {
  _CurveCursor(this._points, int startIndex)
    : _index = startIndex < 0 ? 0 : startIndex;

  final List<ElevationPoint> _points;
  int _index;

  double at(double distance) {
    while (_index + 1 < _points.length &&
        _points[_index + 1].distance <= distance) {
      _index += 1;
    }
    if (_index >= _points.length) return 0;
    final before = _points[_index];
    if (_index + 1 >= _points.length || distance <= before.distance) {
      return before.elevation;
    }
    final after = _points[_index + 1];
    return before.elevation +
        (after.elevation - before.elevation) *
            (distance - before.distance) /
            (after.distance - before.distance);
  }
}
