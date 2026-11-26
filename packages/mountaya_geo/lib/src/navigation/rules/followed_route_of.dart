import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/cumulative_meters.dart';
import '../contracts/followed_route.dart';
import '../contracts/navigation_route.dart';
import '../contracts/navigation_step.dart';
import 'steps_tile.dart';

/// The route a traveller follows: [route]'s geometry, and the steps that tile
/// it (`geo.navigation.stepless-route`).
///
/// A route whose steps tile its geometry is followed by them, unchanged. One
/// with none, a `linestring` segment's or one whose list was refused, is
/// followed as two steps in the same vocabulary: a `depart` from vertex 0 to
/// the last, carrying the route's own duration, none where it states none,
/// and the geometry's great-circle length as `routeLengthMeters` measures it,
/// a vertex that names no place bridged, then a `goal` on the last vertex, of
/// no distance and no duration. Neither names a way or an exit, so both are
/// said in their `Plain` form. Steps that do not tile the geometry are refused
/// as `readDirectionsSteps` refuses them, and the route is followed as one
/// with none.
///
/// The line is measured once, its `cumulativeMeters`, which the route keeps
/// and the departure's length is the last of: a measurement is a haversine
/// per vertex of the whole route.
///
/// It answers `null` for a geometry with no vertex, which is no route to
/// follow.
FollowedRoute? followedRouteOf(NavigationRoute route) {
  final line = route.line;
  final last = line.length - 1;
  if (last < 0) return null;
  final measured = cumulativeMeters(line);
  if (stepsTile(route.steps, line.length)) {
    return FollowedRoute(line: line, steps: route.steps, measured: measured);
  }
  return FollowedRoute(
    line: line,
    measured: measured,
    steps: [
      NavigationStep(
        fromIndex: 0,
        toIndex: last,
        maneuver: rest_schema.ManeuverType.depart,
        distance: measured.last,
        duration: route.duration,
      ),
      NavigationStep(
        fromIndex: last,
        toIndex: last,
        maneuver: rest_schema.ManeuverType.goal,
        distance: 0,
        duration: 0,
      ),
    ],
  );
}
