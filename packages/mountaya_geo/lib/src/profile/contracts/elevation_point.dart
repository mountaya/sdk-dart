import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One sample of an elevation series: how far along the itinerary it stands,
/// the ground's altitude there, where it is, and its place in the series.
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN` and
/// 0 another than -0, as every Geo value compares.
@immutable
final class ElevationPoint {
  /// A sample at [distance] meters, [elevation] meters high, standing at
  /// [lngLat], the [index]th of its series.
  const ElevationPoint({
    required this.distance,
    required this.elevation,
    required this.lngLat,
    required this.index,
  });

  /// Meters from the start of the itinerary, along the ground.
  final double distance;

  /// Meters above sea level.
  final double elevation;

  /// Where the sample stands, `[longitude, latitude]` in degrees, so a hover
  /// can place a marker.
  final List<double> lngLat;

  /// The sample's place in its series, from 0, which a chart quantizes a
  /// pointer position to.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is ElevationPoint &&
      geoEquals(other.distance, distance) &&
      geoEquals(other.elevation, elevation) &&
      geoEquals(other.lngLat, lngLat) &&
      other.index == index;

  @override
  int get hashCode => Object.hash(
    geoHash(distance),
    geoHash(elevation),
    geoHash(lngLat),
    index,
  );

  @override
  String toString() =>
      'ElevationPoint(distance: $distance, elevation: $elevation, '
      'lngLat: $lngLat, index: $index)';
}
