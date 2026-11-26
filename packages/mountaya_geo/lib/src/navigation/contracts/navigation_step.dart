import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';

/// The maneuver of a step where an itinerary's route passes one of its
/// waypoints before its end, `waypoint`: the one member the steps' vocabulary
/// holds beyond REST's `ManeuverType`, which `readItineraryRoute` writes and
/// no surface does, so an adapter reads a surface's `waypoint`, in either
/// spelling, as `unknown` (`geo.navigation.steps`,
/// `geo.navigation.itinerary-route`).
const rest_schema.ManeuverType waypointManeuver = rest_schema.ManeuverType(
  'waypoint',
);

/// One turn-by-turn step of a route, in the one vocabulary every navigation
/// rule reads: REST's, whichever surface wrote the route, and
/// [waypointManeuver] (`geo.navigation.steps`).
///
/// A step covers the inclusive range of the route's vertices from [fromIndex]
/// to [toIndex], and its [maneuver] is the move a traveller makes where it
/// starts. Its [distance] and [duration] are the figures its surface sent: no
/// rule reads [distance] as a distance, since every distance along a route is
/// measured on its line, and [duration] is what the time left is read from.
///
/// A step read from either surface (`readDirectionsSteps`,
/// `readItineraryDirectionsSteps`) names a maneuver of the contract's set,
/// `unknown` for one outside it, and no name for an unnamed way; a step
/// written by hand may hold anything, and the rules read it the same way.
///
/// Two are equal where every member is, each figure as the same number, `NaN`
/// the same as `NaN` and 0 another than -0, as every Geo value compares.
@immutable
final class NavigationStep {
  /// A step over the vertices from [fromIndex] to [toIndex], asking for
  /// [maneuver], with the name and the figures it states, none by default.
  const NavigationStep({
    required this.fromIndex,
    required this.toIndex,
    required this.maneuver,
    this.name,
    this.distance,
    this.duration,
    this.exitNumber,
  });

  /// The first vertex the step covers, an index into the route's geometry.
  final int fromIndex;

  /// The last vertex the step covers, an index into the same geometry.
  final int toIndex;

  /// What the step asks the traveller to do where it starts, a member of
  /// REST's `ManeuverType` or [waypointManeuver].
  final rest_schema.ManeuverType maneuver;

  /// The name of the way the step follows, or `null` where the way has none;
  /// for a [waypointManeuver], the name of the waypoint it passes.
  final String? name;

  /// The step's length in meters as its surface states it, or `null` where it
  /// states none.
  final double? distance;

  /// The step's duration in seconds as its surface states it, or `null` where
  /// it states none.
  final double? duration;

  /// The roundabout exit to take as its surface states it, or `null` where it
  /// states none.
  final int? exitNumber;

  @override
  bool operator ==(Object other) =>
      other is NavigationStep &&
      other.fromIndex == fromIndex &&
      other.toIndex == toIndex &&
      other.maneuver == maneuver &&
      other.name == name &&
      geoEquals(other.distance, distance) &&
      geoEquals(other.duration, duration) &&
      other.exitNumber == exitNumber;

  @override
  int get hashCode => Object.hash(
    fromIndex,
    toIndex,
    maneuver,
    name,
    geoHash(distance),
    geoHash(duration),
    exitNumber,
  );

  @override
  String toString() =>
      'NavigationStep($fromIndex..$toIndex, $maneuver, name: $name, '
      'distance: $distance, duration: $duration, exitNumber: $exitNumber)';
}
