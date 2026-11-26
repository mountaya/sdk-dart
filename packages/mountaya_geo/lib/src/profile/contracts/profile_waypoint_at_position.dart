import '../../geodesy/rules/geo_equals.dart';
import 'profile_waypoint.dart';

/// A waypoint given where it stands on the ground.
final class ProfileWaypointAtPosition extends ProfileWaypoint {
  /// The waypoint [id] standing at [position].
  const ProfileWaypointAtPosition({required String id, required this.position})
    : super(id);

  /// Where it stands, `[longitude, latitude]` in degrees.
  final List<double> position;

  @override
  bool operator ==(Object other) =>
      other is ProfileWaypointAtPosition &&
      other.id == id &&
      geoEquals(other.position, position);

  @override
  int get hashCode => Object.hash(id, geoHash(position));

  @override
  String toString() => 'ProfileWaypointAtPosition($id, $position)';
}
