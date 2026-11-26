import 'dart:math' as math;

import '../../units/contracts/slope_unit.dart';
import '../../units/rules/convert_slope.dart';
import '../contracts/elevation_point.dart';
import '../contracts/profile_class.dart';
import '../contracts/slope_bucket.dart';
import 'grade_at.dart';
import 'profile_totals.dart';

/// The ramp a profile's own steepness is painted from where its caller names
/// no other, the `buckets` `geo/profile-slope-stretches.json` declares: steep
/// descent, descent, flat, ascent and steep ascent at -10, -3, 3 and 10
/// degrees, the angles a walker feels the difference at, coloured green
/// through orange in the direction difficulty runs.
const List<SlopeBucket> slopeBuckets = [
  SlopeBucket(
    from: double.negativeInfinity,
    key: 'steepDescent',
    color: '#e8590c',
  ),
  SlopeBucket(from: -10, key: 'descent', color: '#f59f00'),
  SlopeBucket(from: -3, key: 'flat', color: '#2f9e44'),
  SlopeBucket(from: 3, key: 'ascent', color: '#f59f00'),
  SlopeBucket(from: 10, key: 'steepAscent', color: '#e8590c'),
];

/// An itinerary's own steepness as the stretches its profile's curve is
/// painted in, in distance order, each labelled with its bucket's key
/// (`geo.profile.slope-stretches`).
///
/// Each sample of [points] after the first ends a stretch from the sample
/// before it, and the first reads the stretch it starts. A stretch at least
/// [gradeWindowMeters] long reads as its own slope, its rise over its run,
/// since a thinned long itinerary carries a sample every few hundred meters
/// and a window centred on it would straddle the stretches either side; a
/// shorter one reads [gradeAt] at its sample, since two noisy samples a few
/// meters apart are no cliff. The slope falls in the last of [buckets] whose
/// `from` it reaches, the first where it reaches none. Neighbours of one
/// bucket merge into one stretch, each stretch starts where the one before it
/// ends, and one of no length is left out. A series of fewer than two samples,
/// or a ramp of no bucket, has none.
List<ProfileClass> slopeStretches(
  List<ElevationPoint> points, {
  List<SlopeBucket> buckets = slopeBuckets,
}) {
  if (points.length < 2 || buckets.isEmpty) return const [];
  final lowest = buckets.first;
  final stretches = <ProfileClass>[];
  for (var index = 0; index < points.length; index++) {
    final point = points[index];
    final grade = _stretchGrade(points, index);
    if (grade == null) continue;
    var bucket = lowest;
    for (final candidate in buckets) {
      if (grade >= candidate.from) bucket = candidate;
    }
    if (stretches.isNotEmpty && stretches.last.label == bucket.key) {
      final open = stretches.last;
      stretches[stretches.length - 1] = open.spanning(
        open.from,
        point.distance,
      );
      continue;
    }
    final from = stretches.isEmpty ? point.distance : stretches.last.to;
    stretches.add(
      ProfileClass(
        from: from,
        to: point.distance,
        color: bucket.color,
        label: bucket.key,
      ),
    );
  }
  return [
    for (final stretch in stretches)
      if (stretch.to > stretch.from) stretch,
  ];
}

/// The slope of the stretch of [points] that ends at the sample at [index], in
/// degrees: its own where the sample before it stands at least the grade window
/// back, else the grade at the sample.
///
/// The first sample reads the stretch it starts.
double? _stretchGrade(List<ElevationPoint> points, int index) {
  final start = points[math.max(0, index - 1)];
  final end = points[math.max(1, index)];
  final run = end.distance - start.distance;
  if (run >= gradeWindowMeters) {
    return convertSlope(
      (end.elevation - start.elevation) / run,
      SlopeUnit.ratio,
      SlopeUnit.degrees,
    );
  }
  return gradeAt(points, points[index].distance);
}
