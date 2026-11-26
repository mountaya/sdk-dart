import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';

/// What one stretch of an itinerary measures, as a segment row states it
/// (`geo.profile.segment-rows`), and, any of its figures given, what a caller
/// states over the figures a row reads off the itinerary's geometry: the
/// server's own, computed over the full track, where the geometry can only
/// estimate them.
///
/// Meters and seconds throughout, a loss stated positive as the wire states
/// it, and every figure `null` where there is none, since an itinerary with no
/// altitude has a length and nothing else. Two are equal where they hold the
/// same figures, each number as the same number and the difficulty as
/// written, as every Geo value compares.
@immutable
final class ItinerarySegmentRowMetrics {
  /// The figures of a stretch, each `null` where it has none.
  const ItinerarySegmentRowMetrics({
    this.distance,
    this.sectionDistance,
    this.ascent,
    this.descent,
    this.sectionAscent,
    this.sectionDescent,
    this.altitudeMin,
    this.altitudeMax,
    this.duration,
    this.difficulty,
  });

  /// The meters from the start of the itinerary to the end of the stretch.
  final double? distance;

  /// The meters the stretch covers alone.
  final double? sectionDistance;

  /// The meters climbed from the start of the itinerary to the end of the
  /// stretch.
  final double? ascent;

  /// The meters lost from the start of the itinerary to the end of the
  /// stretch, stated positive.
  final double? descent;

  /// The meters the stretch climbs alone.
  final double? sectionAscent;

  /// The meters the stretch loses alone, stated positive.
  final double? sectionDescent;

  /// The lowest altitude on the stretch, in meters above sea level.
  final double? altitudeMin;

  /// The highest altitude on the stretch, in meters above sea level.
  final double? altitudeMax;

  /// The seconds the stretch is expected to take, which no geometry implies.
  final double? duration;

  /// The stretch's grade as the itinerary's taxonomy writes it, which no
  /// geometry implies and no element ranks.
  final rest_schema.TrailDifficultyType? difficulty;

  List<double?> get _numbers => [
    distance,
    sectionDistance,
    ascent,
    descent,
    sectionAscent,
    sectionDescent,
    altitudeMin,
    altitudeMax,
    duration,
  ];

  @override
  bool operator ==(Object other) =>
      other is ItinerarySegmentRowMetrics &&
      geoEquals(other._numbers, _numbers) &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(geoHash(_numbers), difficulty);

  @override
  String toString() =>
      'ItinerarySegmentRowMetrics(distance: $distance, '
      'sectionDistance: $sectionDistance, ascent: $ascent, '
      'descent: $descent, sectionAscent: $sectionAscent, '
      'sectionDescent: $sectionDescent, altitudeMin: $altitudeMin, '
      'altitudeMax: $altitudeMax, duration: $duration, '
      'difficulty: $difficulty)';
}
