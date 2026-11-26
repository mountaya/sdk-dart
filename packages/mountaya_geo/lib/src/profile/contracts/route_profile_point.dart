import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One sample a climb is read on: how far along the itinerary it stands, in
/// kilometers, and the ground's altitude there (`geo.profile.climbs`).
///
/// The distance is in kilometers because the climb's windows are read in
/// kilometers, and a run measured in kilometers is not always the same double
/// as one measured in meters and divided: 1.2 - 0.9 is under 0.3. Two are
/// equal where they hold the same numbers, as every Geo value compares.
@immutable
final class RouteProfilePoint {
  /// A sample [distanceKm] kilometers along, [elevation] meters high.
  const RouteProfilePoint({required this.distanceKm, required this.elevation});

  /// Kilometers from the start of the itinerary.
  final double distanceKm;

  /// Meters above sea level.
  final double elevation;

  @override
  bool operator ==(Object other) =>
      other is RouteProfilePoint &&
      geoEquals(other.distanceKm, distanceKm) &&
      geoEquals(other.elevation, elevation);

  @override
  int get hashCode => Object.hash(geoHash(distanceKm), geoHash(elevation));

  @override
  String toString() =>
      'RouteProfilePoint(distanceKm: $distanceKm, elevation: $elevation)';
}
