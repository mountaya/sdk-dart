import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// What one waypoint row states (`geo.profile.waypoint-rows`): the running
/// distance to its place, the figures of the stretch that reaches it, the
/// running climb and loss, and the place's own altitude, a single reading,
/// since a place is a point.
///
/// Meters throughout, a loss stated positive, every figure but the distance
/// `null` where there is none. Two are equal where they hold the same figures,
/// each number as the same number, as every Geo value compares.
@immutable
final class ItineraryWaypointRowMetrics {
  /// The figures of a row reaching a place [distance] meters along.
  const ItineraryWaypointRowMetrics({
    required this.distance,
    this.sectionDistance,
    this.ascent,
    this.descent,
    this.sectionAscent,
    this.sectionDescent,
    this.altitude,
  });

  /// The meters from the start of the itinerary to the place.
  final double distance;

  /// The meters covered since the previous place, or since the start for the
  /// first row.
  final double? sectionDistance;

  /// The meters climbed from the start of the itinerary to the place.
  final double? ascent;

  /// The meters lost from the start of the itinerary to the place, stated
  /// positive.
  final double? descent;

  /// The meters climbed since the previous place.
  final double? sectionAscent;

  /// The meters lost since the previous place, stated positive.
  final double? sectionDescent;

  /// The curve's altitude at the place, in meters above sea level.
  final double? altitude;

  List<double?> get _numbers => [
    distance,
    sectionDistance,
    ascent,
    descent,
    sectionAscent,
    sectionDescent,
    altitude,
  ];

  @override
  bool operator ==(Object other) =>
      other is ItineraryWaypointRowMetrics &&
      geoEquals(other._numbers, _numbers);

  @override
  int get hashCode => geoHash(_numbers);

  @override
  String toString() =>
      'ItineraryWaypointRowMetrics(distance: $distance, '
      'sectionDistance: $sectionDistance, ascent: $ascent, '
      'descent: $descent, sectionAscent: $sectionAscent, '
      'sectionDescent: $sectionDescent, altitude: $altitude)';
}
