import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/names_place.dart';
import '../../geodesy/rules/haversine_meters.dart';
import '../../profile/rules/resolve_waypoints.dart';
import '../contracts/navigation_route.dart';
import '../contracts/navigation_step.dart';
import 'followed_route_of.dart';
import 'read_itinerary_directions_steps.dart';
import 'way_name.dart';

/// A segment holding a line, followed as a route is: its line, its steps and
/// its own duration.
typedef _Followed = ({
  List<List<double>> line,
  List<NavigationStep> steps,
  double? duration,
});

/// A waypoint that names a place, with the name it is said by.
typedef _Named = ({String name, List<double> point});

/// The one route a traveller follows over an itinerary's [segments], their
/// steps joined into one list, or `null` where no segment holds a line
/// (`geo.navigation.itinerary-route`).
///
/// The segments are taken in chain order, a stable order by `position`, two
/// at one position keeping the order they are listed in, and so are the
/// [waypoints]. A segment's line is its LineString: the geometry itself where
/// it is one, else the first LineString its GeometryCollection holds, the
/// MultiPoint of its vias beside it left out; a segment holding none, or one
/// of no vertex, is passed over, its duration with it. Each segment holding a
/// line is followed as `followedRouteOf` follows a route: by its own steps,
/// read by `readItineraryDirectionsSteps`, where they tile its line, and
/// otherwise as a departure over it and an arrival on its last vertex.
///
/// The lines are laid end to end, every vertex as written: a line that starts
/// on the very longitude and latitude the line before it ends on drops that
/// vertex, so the joint is one vertex, the earlier line's, its elevation
/// included, and a line that starts anywhere else keeps it, its first step
/// reaching back to the vertex the line before it ends on, so the leg across
/// the gap is that step's. Every step is moved on by the index its line
/// starts at, so the joined steps tile the joined line.
///
/// A traveller arrives only where the last line ends, so the last step of
/// every other segment holding a line, where it is a `goal`, is said as a
/// [waypointManeuver]: it keeps its range and its figures, and its name is
/// that of the waypoint standing where the segment's line ends, the nearest
/// whose Point lies within [waypointProximityMeters] of that vertex by
/// `haversineMeters`, of two as near the first in chain order, among the
/// waypoints whose name `wayName` reads as one, and none where no named
/// waypoint stands within reach. A segment's first step that is a `depart`
/// naming no way, right after a waypoint, is folded into it, since a step
/// carries no heading: the waypoint runs on to where the departure ends, its
/// distance and its duration the two summed, each none where either is. A
/// departure that names a way is kept, since it names the way to take.
///
/// The route's duration is the segments' durations summed in chain order,
/// `null` where a segment holding a line states none.
NavigationRoute? readItineraryRoute(
  List<rest_schema.ItinerarySegment> segments, {
  required List<rest_schema.ItineraryWaypoint> waypoints,
}) {
  final followed = <_Followed>[
    for (final segment in _chainOrder(segments, (each) => each.position))
      ?_followed(segment),
  ];
  if (followed.isEmpty) return null;
  final named = <_Named>[
    for (final waypoint in _chainOrder(waypoints, (each) => each.position))
      if (wayName(waypoint.name) case final name?)
        if (_firstPoint(waypoint.geojson) case final point?
            when namesPlace(point))
          (name: name, point: point),
  ];

  final line = <List<double>>[];
  final steps = <NavigationStep>[];
  double? duration = 0;
  for (final (index, segment) in followed.indexed) {
    final head = segment.line.first;
    final joins =
        line.isNotEmpty && head[0] == line.last[0] && head[1] == line.last[1];
    final offset = joins ? line.length - 1 : line.length;
    final reachesBack = line.isNotEmpty && !joins;
    line.addAll(joins ? segment.line.skip(1) : segment.line);
    final last = segment.steps.length - 1;
    for (final (position, step) in segment.steps.indexed) {
      final arrivesBeforeTheEnd =
          position == last &&
          index < followed.length - 1 &&
          step.maneuver == rest_schema.ManeuverType.goal;
      final moved = NavigationStep(
        fromIndex: position == 0 && reachesBack
            ? offset - 1
            : step.fromIndex + offset,
        toIndex: step.toIndex + offset,
        maneuver: arrivesBeforeTheEnd ? waypointManeuver : step.maneuver,
        name: arrivesBeforeTheEnd
            ? _waypointNameAt(segment.line.last, named)
            : step.name,
        distance: step.distance,
        duration: step.duration,
        exitNumber: step.exitNumber,
      );
      final previous = steps.isEmpty ? null : steps.last;
      if (position == 0 &&
          previous != null &&
          previous.maneuver == waypointManeuver &&
          moved.maneuver == rest_schema.ManeuverType.depart &&
          wayName(moved.name) == null) {
        steps.last = NavigationStep(
          fromIndex: previous.fromIndex,
          toIndex: moved.toIndex,
          maneuver: waypointManeuver,
          name: previous.name,
          distance: _sum(previous.distance, moved.distance),
          duration: _sum(previous.duration, moved.duration),
          exitNumber: previous.exitNumber,
        );
        continue;
      }
      steps.add(moved);
    }
    duration = _sum(duration, segment.duration);
  }
  return NavigationRoute(line: line, steps: steps, duration: duration);
}

/// [members] in chain order: a stable order by [position], two at one
/// position keeping the order they are listed in, which `List.sort` alone
/// does not keep past a short list.
List<T> _chainOrder<T>(List<T> members, int Function(T member) position) {
  final indexed = [for (var index = 0; index < members.length; index++) index];
  indexed.sort((a, b) {
    final byPosition = position(members[a]).compareTo(position(members[b]));
    return byPosition != 0 ? byPosition : a.compareTo(b);
  });
  return [for (final index in indexed) members[index]];
}

/// [segment] followed as a route is, or `null` where it holds no line.
_Followed? _followed(rest_schema.ItinerarySegment segment) {
  final line = _firstLine(segment.geojson);
  if (line == null || line.isEmpty) return null;
  final route = followedRouteOf(
    NavigationRoute(
      line: line,
      steps: readItineraryDirectionsSteps(
        segment.steps,
        coordinateCount: line.length,
      ).steps,
      duration: segment.duration,
    ),
  );
  if (route == null) return null;
  return (line: line, steps: route.steps, duration: segment.duration);
}

/// The first LineString [geometry] is or holds, depth first through its
/// collections, or `null` where it holds none.
List<List<double>>? _firstLine(GeoJsonGeometry? geometry) => switch (geometry) {
  GeoJsonLineString(:final coordinates) => coordinates,
  GeoJsonGeometryCollection(:final geometries) => _firstOf(
    geometries,
    _firstLine,
  ),
  _ => null,
};

/// The first Point [geometry] is or holds, depth first through its
/// collections, or `null` where it holds none.
List<double>? _firstPoint(GeoJsonGeometry? geometry) => switch (geometry) {
  GeoJsonPoint(:final coordinates) => coordinates,
  GeoJsonGeometryCollection(:final geometries) => _firstOf(
    geometries,
    _firstPoint,
  ),
  _ => null,
};

T? _firstOf<T>(
  List<GeoJsonGeometry> geometries,
  T? Function(GeoJsonGeometry) read,
) {
  for (final member in geometries) {
    if (read(member) case final found?) return found;
  }
  return null;
}

/// The name of the waypoint standing where a line ends at [vertex]: the
/// nearest of [named] within [waypointProximityMeters], the first of two as
/// near, or `null` where none stands within reach or [vertex] names no place.
String? _waypointNameAt(List<double> vertex, List<_Named> named) {
  if (!namesPlace(vertex)) return null;
  ({String name, double meters})? nearest;
  for (final waypoint in named) {
    final meters = haversineMeters(waypoint.point, vertex);
    if (meters <= waypointProximityMeters &&
        (nearest == null || meters < nearest.meters)) {
      nearest = (name: waypoint.name, meters: meters);
    }
  }
  return nearest?.name;
}

/// [a] and [b] summed, or `null` where either is.
double? _sum(double? a, double? b) => a == null || b == null ? null : a + b;
