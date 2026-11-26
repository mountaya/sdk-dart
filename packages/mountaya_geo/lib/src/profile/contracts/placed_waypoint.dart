import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_waypoint.dart';

/// One placement of a waypoint on an itinerary's distance axis: one pass of
/// the line, so a place the itinerary passes twice is placed twice
/// (`geo.profile.resolve-waypoints`).
///
/// Two are equal where they hold the same key, the same waypoint and the same
/// number, as every Geo value compares.
@immutable
final class PlacedWaypoint {
  /// The pass [key] of [waypoint], standing [distance] meters along.
  const PlacedWaypoint({
    required this.key,
    required this.waypoint,
    required this.distance,
  });

  /// An identifier unique per placement: `id#pass`, counting the waypoint's
  /// passes from zero, `hut#1`.
  final String key;

  /// The waypoint placed.
  final ProfileWaypoint waypoint;

  /// Meters from the start of the itinerary.
  final double distance;

  @override
  bool operator ==(Object other) =>
      other is PlacedWaypoint &&
      other.key == key &&
      other.waypoint == waypoint &&
      geoEquals(other.distance, distance);

  @override
  int get hashCode => Object.hash(key, waypoint, geoHash(distance));

  @override
  String toString() => 'PlacedWaypoint($key, $waypoint, $distance)';
}
