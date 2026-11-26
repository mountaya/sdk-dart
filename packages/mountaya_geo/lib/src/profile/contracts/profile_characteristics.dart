import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';

/// The summary an itinerary's profile states, folded from its segments'
/// stored metrics and its waypoints (`geo.profile.characteristics`).
///
/// Each figure is `null` until a segment states it. Two are equal where they
/// hold the same figures, numbers compared as every Geo value compares.
@immutable
final class ProfileCharacteristics {
  /// A summary of the figures given.
  const ProfileCharacteristics({
    required this.distance,
    required this.duration,
    required this.durationPartial,
    required this.ascent,
    required this.descent,
    required this.altitudeMin,
    required this.altitudeMax,
    required this.slopeMin,
    required this.slopeMax,
    required this.stopDuration,
    required this.trailDifficultyMin,
    required this.trailDifficultyMax,
  });

  /// The segments' distances summed, in meters.
  final double? distance;

  /// The segments' durations summed, in seconds: moving time, the stops
  /// apart.
  final double? duration;

  /// Whether some segments state a duration and others do not, so [duration]
  /// is not the whole route's.
  final bool durationPartial;

  /// The segments' ascents summed, in meters.
  final int? ascent;

  /// The segments' descents summed, in meters.
  final int? descent;

  /// The lowest altitude any segment states, in meters.
  final int? altitudeMin;

  /// The highest altitude any segment states, in meters.
  final int? altitudeMax;

  /// The steepest descending gradient any segment states, in degrees.
  final double? slopeMin;

  /// The steepest ascending gradient any segment states, in degrees.
  final double? slopeMax;

  /// The waypoints' planned stops summed, in seconds, apart from [duration]
  /// since it is no moving time.
  final int? stopDuration;

  /// The easiest stretch's trail difficulty, by its rank within its scale, the
  /// wire's own value.
  final rest_schema.TrailDifficultyType? trailDifficultyMin;

  /// The hardest stretch's trail difficulty, by its rank within its scale, the
  /// wire's own value.
  final rest_schema.TrailDifficultyType? trailDifficultyMax;

  List<Object?> get _fields => [
    distance,
    duration,
    durationPartial,
    ascent,
    descent,
    altitudeMin,
    altitudeMax,
    slopeMin,
    slopeMax,
    stopDuration,
    trailDifficultyMin,
    trailDifficultyMax,
  ];

  @override
  bool operator ==(Object other) =>
      other is ProfileCharacteristics && geoEquals(other._fields, _fields);

  @override
  int get hashCode => geoHash(_fields);

  @override
  String toString() =>
      'ProfileCharacteristics(distance: $distance, duration: $duration, '
      'durationPartial: $durationPartial, ascent: $ascent, '
      'descent: $descent, altitudeMin: $altitudeMin, '
      'altitudeMax: $altitudeMax, slopeMin: $slopeMin, slopeMax: $slopeMax, '
      'stopDuration: $stopDuration, '
      'trailDifficultyMin: $trailDifficultyMin, '
      'trailDifficultyMax: $trailDifficultyMax)';
}
