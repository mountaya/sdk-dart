import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'elevation_point.dart';

/// An itinerary read for its profile: cumulative distance against altitude,
/// the input every other profile rule takes (`geo.profile.elevation-series`).
///
/// [totalDistance] is the whole itinerary's, whether or not it carried
/// elevation, so a flat 2D itinerary still states how long it is, and [points]
/// holds only the vertices that carried an altitude, thinned to the series'
/// ceiling. The altitude range is the whole line's, thinned or not. Two are
/// equal where they hold the same samples and the same numbers, as every Geo
/// value compares.
@immutable
final class ElevationSeries {
  /// A series of [points] over an itinerary [totalDistance] meters long, its
  /// altitude range [minElevation] to [maxElevation].
  const ElevationSeries({
    required this.points,
    required this.totalDistance,
    required this.minElevation,
    required this.maxElevation,
  });

  /// The samples, ascending by distance, each numbered by its place here.
  final List<ElevationPoint> points;

  /// Meters, over every vertex walked, including the ones that carried no
  /// altitude.
  final double totalDistance;

  /// The lowest altitude any vertex carried, or `null` where none carried one.
  final double? minElevation;

  /// The highest altitude any vertex carried, or `null` where none carried
  /// one.
  final double? maxElevation;

  /// Whether any vertex carried an altitude, which is whether the series has a
  /// sample.
  bool get hasElevation => points.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is ElevationSeries &&
      geoEquals(other.points, points) &&
      geoEquals(other.totalDistance, totalDistance) &&
      geoEquals(other.minElevation, minElevation) &&
      geoEquals(other.maxElevation, maxElevation);

  @override
  int get hashCode => Object.hash(
    geoHash(points),
    geoHash(totalDistance),
    geoHash(minElevation),
    geoHash(maxElevation),
  );

  @override
  String toString() =>
      'ElevationSeries(points: $points, totalDistance: $totalDistance, '
      'minElevation: $minElevation, maxElevation: $maxElevation)';
}
