import '../../geodesy/rules/geo_equals.dart';
import 'profile_waypoint.dart';

/// A waypoint given where it stands on the axis already.
final class ProfileWaypointAtDistance extends ProfileWaypoint {
  /// The waypoint [id] standing [distance] meters from the itinerary's start.
  const ProfileWaypointAtDistance({required String id, required this.distance})
    : super(id);

  /// Meters from the start of the itinerary.
  final double distance;

  @override
  bool operator ==(Object other) =>
      other is ProfileWaypointAtDistance &&
      other.id == id &&
      geoEquals(other.distance, distance);

  @override
  int get hashCode => Object.hash(id, geoHash(distance));

  @override
  String toString() => 'ProfileWaypointAtDistance($id, $distance)';
}
