import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';

/// An itinerary's figures as a surface states them, each the one stated over
/// the one derived (`resolveCharacteristics`): what the server computed where
/// it computed it, and what the profile reads off the geometry where it did
/// not, plus the three no geometry answers, the duration, the steepest descent
/// and the trail difficulty (`geo.profile.stat-strip`).
///
/// Meters, seconds and degrees, a loss stated positive, every figure `null`
/// where there is none. Two are equal where they hold the same figures, each
/// number as the same number and each difficulty as written, as every Geo
/// value compares.
@immutable
final class ResolvedCharacteristics {
  /// The figures of an itinerary, each `null` where it has none.
  const ResolvedCharacteristics({
    this.distance,
    this.duration,
    this.ascent,
    this.descent,
    this.altitudeMin,
    this.altitudeMax,
    this.slopeMin,
    this.slopeMax,
    this.trailDifficultyMin,
    this.trailDifficultyMax,
  });

  /// The itinerary's length, in meters.
  final double? distance;

  /// The seconds the itinerary is expected to take.
  final double? duration;

  /// The meters climbed.
  final double? ascent;

  /// The meters lost, stated positive.
  final double? descent;

  /// The lowest altitude, in meters above sea level.
  final double? altitudeMin;

  /// The highest altitude, in meters above sea level.
  final double? altitudeMax;

  /// The steepest descending grade, in degrees, negative.
  final double? slopeMin;

  /// The steepest ascending grade, in degrees.
  final double? slopeMax;

  /// The easiest stretch's difficulty, as the itinerary writes it.
  final rest_schema.TrailDifficultyType? trailDifficultyMin;

  /// The hardest stretch's difficulty, as the itinerary writes it.
  final rest_schema.TrailDifficultyType? trailDifficultyMax;

  List<double?> get _numbers => [
    distance,
    duration,
    ascent,
    descent,
    altitudeMin,
    altitudeMax,
    slopeMin,
    slopeMax,
  ];

  @override
  bool operator ==(Object other) =>
      other is ResolvedCharacteristics &&
      geoEquals(other._numbers, _numbers) &&
      other.trailDifficultyMin == trailDifficultyMin &&
      other.trailDifficultyMax == trailDifficultyMax;

  @override
  int get hashCode =>
      Object.hash(geoHash(_numbers), trailDifficultyMin, trailDifficultyMax);

  @override
  String toString() =>
      'ResolvedCharacteristics(distance: $distance, duration: $duration, '
      'ascent: $ascent, descent: $descent, altitudeMin: $altitudeMin, '
      'altitudeMax: $altitudeMax, slopeMin: $slopeMin, slopeMax: $slopeMax, '
      'trailDifficultyMin: $trailDifficultyMin, '
      'trailDifficultyMax: $trailDifficultyMax)';
}
