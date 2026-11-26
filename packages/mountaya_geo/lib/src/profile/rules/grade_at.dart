import 'dart:math' as math;

import '../../units/contracts/slope_unit.dart';
import '../../units/rules/convert_slope.dart';
import '../contracts/elevation_point.dart';
import 'elevation_at.dart';
import 'profile_totals.dart';

/// How steep an itinerary is [distance] meters from its start, in degrees,
/// negative for a descent (`geo.profile.grade-at`).
///
/// It is the slope across the [gradeWindowMeters] of curve centred on the
/// distance, cut to the part of that window [points] hold, each end read on
/// the line between the two samples either side of it, so the run is the
/// window's width whatever the samples' spacing and two noisy samples ten
/// meters apart are no cliff. `null` where the window holds no length of the
/// curve: a series of fewer than two samples, and a distance farther from the
/// curve than half the window.
double? gradeAt(List<ElevationPoint> points, double distance) {
  if (points.isEmpty) return null;
  const half = gradeWindowMeters / 2;
  final from = math.max(points.first.distance, distance - half);
  final to = math.min(points.last.distance, distance + half);
  if (!(to > from)) return null;
  final start = elevationAt(points, from);
  final end = elevationAt(points, to);
  if (start == null || end == null) return null;
  return convertSlope(
    (end - start) / (to - from),
    SlopeUnit.ratio,
    SlopeUnit.degrees,
  );
}
