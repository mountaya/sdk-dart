import 'dart:math' as math;

import '../contracts/elevation_point.dart';
import '../contracts/elevation_series.dart';
import '../contracts/profile_totals.dart';
import 'altitude_band.dart';
import 'cumulative_elevation.dart';
import 'elevation_at.dart';
import 'steepest_grade.dart';

/// A difference this near zero is a floating-point tail of two large
/// accumulations, and is zero.
const double _accumulationTail = 1e-6;

/// The stretch of [series] between the distances [from] and [to], in meters
/// from the itinerary's start, read off one cumulative scan of the whole series
/// (`geo.profile.range-totals`).
///
/// A range given backwards is read in order.
///
/// Its ascent and descent are differences of the series' cumulative readings
/// at its two ends, each reading interpolated linearly between the samples
/// either side of it, so the stretches of an itinerary sum to its totals
/// exactly and the noise threshold never restarts at a boundary. Its distance
/// is the stretch's own length, and its altitude band and steepest grade are
/// its own, read on the curve between samples, so a stretch shorter than the
/// gap between two samples still states a band and a grade. Over the whole
/// itinerary it answers what `profileTotals` answers.
///
/// A stretch the samples do not reach states no band and no grade, and a
/// series with no sample states the stretch's length alone.
ProfileTotals rangeTotals(ElevationSeries series, double from, double to) {
  final points = series.points;
  final start = math.min(from, to);
  final end = math.max(from, to);
  if (points.isEmpty) {
    return ProfileTotals(
      distance: end - start,
      ascent: null,
      descent: null,
      elevationMin: null,
      elevationMax: null,
      gradeMax: null,
    );
  }
  final cumulative = cumulativeElevation(points);
  final ascent =
      _readCumulative(points, cumulative.ascent, end) -
      _readCumulative(points, cumulative.ascent, start);
  final descent =
      _readCumulative(points, cumulative.descent, end) -
      _readCumulative(points, cumulative.descent, start);
  final band = altitudeBand(points, start, end);
  return ProfileTotals(
    distance: end - start,
    ascent: _nonNegative(ascent),
    descent: _nonNegative(descent),
    elevationMin: band?.$1,
    elevationMax: band?.$2,
    gradeMax: steepestGrade(points, start, end),
  );
}

/// A difference of two readings, zero where it is a floating-point tail of
/// zero and never under it.
double _nonNegative(double value) =>
    value.abs() < _accumulationTail ? 0 : math.max(0.0, value);

/// The cumulative [totals] of [points] read at [distance], linearly between the
/// two samples either side of it rather than snapped to the nearer, so a
/// boundary a few meters from a sample never gives that sample's whole step to
/// one side.
///
/// Before the first sample it reads the first, past the last the last.
double _readCumulative(
  List<ElevationPoint> points,
  List<double> totals,
  double distance,
) {
  if (distance <= points.first.distance) return totals.first;
  if (distance >= points.last.distance) return totals.last;
  final after = firstIndexAtOrPast(points, distance);
  if (after <= 0 || after >= points.length) return totals.last;
  final start = points[after - 1];
  final end = points[after];
  final low = totals[after - 1];
  final high = totals[after];
  final run = end.distance - start.distance;
  return run <= 0
      ? high
      : low + (high - low) * (distance - start.distance) / run;
}
