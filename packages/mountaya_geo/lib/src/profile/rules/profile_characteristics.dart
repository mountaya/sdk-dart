import 'dart:math' as math;

import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/profile_characteristics.dart';
import 'trail_difficulty_rank.dart';

/// The summary an itinerary's profile states, folded from its [segments]'
/// stored metrics and its [waypoints], as the REST API answers both
/// (`geo.profile.characteristics`).
///
/// Distance, duration, ascent and descent are summed, the altitude band and
/// the slope range, `gradient_min` to `gradient_max`, are the extremes, and
/// each stays `null` until a segment states it, a figure a segment leaves
/// `null` being left out. A duration some segments state and others do not is
/// marked partial; none stated is no duration, and not partial. The
/// trail-difficulty range is the easiest and the hardest stretch by
/// [trailDifficultyRank], a grade of no rank, `unknown` included, taking no
/// place on it, and of two grades of one rank the first listed holds. The
/// planned stops are the waypoints' `stop_duration` summed, `null` where none
/// states one.
ProfileCharacteristics profileCharacteristics(
  List<rest_schema.ItinerarySegment> segments, {
  List<rest_schema.ItineraryWaypoint> waypoints = const [],
}) {
  double? distance;
  double? duration;
  int? ascent;
  int? descent;
  int? altitudeMin;
  int? altitudeMax;
  double? slopeMin;
  double? slopeMax;
  var withDuration = 0;
  (int, rest_schema.TrailDifficultyType)? easiest;
  (int, rest_schema.TrailDifficultyType)? hardest;
  for (final segment in segments) {
    distance = _sum(distance, segment.distance);
    duration = _sum(duration, segment.duration);
    if (segment.duration != null) withDuration += 1;
    ascent = _sum(ascent, segment.ascent);
    descent = _sum(descent, segment.descent);
    altitudeMin = _extreme(altitudeMin, segment.altitude_min, math.min);
    altitudeMax = _extreme(altitudeMax, segment.altitude_max, math.max);
    slopeMin = _extreme(slopeMin, segment.gradient_min, math.min);
    slopeMax = _extreme(slopeMax, segment.gradient_max, math.max);
    for (final entry
        in segment.trail_difficulty_info ??
            const <rest_schema.TrailDifficultyInfo>[]) {
      final grade = entry.value;
      final rank = trailDifficultyRank(grade);
      if (rank == null) continue;
      if (hardest == null || rank > hardest.$1) hardest = (rank, grade);
      if (easiest == null || rank < easiest.$1) easiest = (rank, grade);
    }
  }
  int? stopDuration;
  for (final waypoint in waypoints) {
    stopDuration = _sum(stopDuration, waypoint.timing?.stop_duration);
  }
  return ProfileCharacteristics(
    distance: distance,
    duration: duration,
    durationPartial: withDuration > 0 && withDuration < segments.length,
    ascent: ascent,
    descent: descent,
    altitudeMin: altitudeMin,
    altitudeMax: altitudeMax,
    slopeMin: slopeMin,
    slopeMax: slopeMax,
    stopDuration: stopDuration,
    trailDifficultyMin: easiest?.$2,
    trailDifficultyMax: hardest?.$2,
  );
}

/// The sum of [a] and [b], either left out where it is `null`, and `null`
/// where both are.
T? _sum<T extends num>(T? a, T? b) {
  if (a == null) return b;
  if (b == null) return a;
  return (a + b) as T;
}

/// The extreme [pick] takes of [a] and [b], either left out where it is
/// `null`, and `null` where both are.
T? _extreme<T extends num>(T? a, T? b, T Function(T, T) pick) {
  if (a == null) return b;
  if (b == null) return a;
  return pick(a, b);
}
