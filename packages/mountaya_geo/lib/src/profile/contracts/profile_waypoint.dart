import 'package:meta/meta.dart';

/// A waypoint a caller places on an itinerary's distance axis
/// (`geo.profile.resolve-waypoints`): given at a position, a
/// `ProfileWaypointAtPosition`, it stands at every pass of the line near it,
/// and given at a distance, a `ProfileWaypointAtDistance`, it stands there.
///
/// The family is the two kinds and no other, each in a file of its own; two
/// are equal where they are of one kind and hold the same id and the same
/// numbers, as every Geo value compares.
@immutable
abstract base class ProfileWaypoint {
  /// A waypoint keyed by [id].
  const ProfileWaypoint(this.id);

  /// The caller's own id, which a placement's key is built from.
  final String id;
}
