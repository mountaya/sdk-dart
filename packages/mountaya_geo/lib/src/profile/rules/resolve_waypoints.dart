import 'dart:math' as math;

import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/placed_waypoint.dart';
import '../contracts/profile_waypoint.dart';
import '../contracts/profile_waypoint_at_distance.dart';
import '../contracts/profile_waypoint_at_position.dart';
import 'marker_passes.dart';
import 'walk_line.dart';

/// How near the line must come to a place for the approach to count as a
/// pass, the `proximityMeters` `geo/resolve-waypoints.json` declares.
///
/// Tight on purpose: it is what separates one pass from the next, so a
/// lollipop's junction is marked twice.
const double waypointProximityMeters = 60;

/// How far off the line a place may stand and still be one of the
/// itinerary's own, the `belongingMeters` `geo/resolve-waypoints.json`
/// declares: an aid station in a village the trail passes stands a few hundred
/// meters off it.
const double waypointBelongingMeters = 2000;

/// [waypoints] placed on the distance axis of [geometry], walked as an
/// elevation series walks it, in meters from its start
/// (`geo.profile.resolve-waypoints`).
///
/// A waypoint given at a distance stands there. One given at a position stands
/// at every pass of the line within [waypointProximityMeters], each run of
/// near legs one pass at its nearest point; one with no such pass stands at
/// its single nearest approach within [waypointBelongingMeters], and one
/// farther than that, or at a position that names no place, is not placed.
///
/// A forward sweep in the order the waypoints are listed gives each its
/// primary pass: the first at or after the pass the waypoint before it took,
/// or its last where every one lies behind. So a loop's start and finish
/// stand at zero and at the total. Any other pass of a waypoint is placed only
/// where no primary pass lies within [waypointProximityMeters] of it.
/// Placements are ordered by distance, then by the order the waypoints are
/// listed, and each is keyed `id#pass`, counting that id's passes from zero.
///
/// Each waypoint is the one at its place in the list: two given the same id
/// are two waypoints, and their keys count passes of that id across both. A
/// distance that is not a number places nothing.
List<PlacedWaypoint> resolveWaypoints(
  GeoJsonGeometry? geometry,
  List<ProfileWaypoint> waypoints,
) => [
  for (final pass in waypointPasses(geometry, waypoints))
    PlacedWaypoint(
      key: pass.key,
      waypoint: waypoints[pass.listed],
      distance: pass.distance,
    ),
];

/// One placement of a listed waypoint as [resolveWaypoints] places it: its
/// key, the waypoint's place in the list, its distance, and whether it is the
/// waypoint's primary pass, the one the forward sweep gives it, which the
/// figures stated for a place belong to.
final class WaypointPass {
  /// The pass [key] of the [listed]th waypoint, [distance] meters along.
  const WaypointPass(
    this.key,
    this.listed,
    this.distance, {
    required this.isPrimary,
  });

  /// An identifier unique per placement: `id#pass`.
  final String key;

  /// The waypoint's place in the list given.
  final int listed;

  /// Meters from the start of the itinerary.
  final double distance;

  /// Whether this is the waypoint's primary pass.
  final bool isPrimary;
}

/// [waypoints] placed as [resolveWaypoints] states, each placement saying
/// whether it is its waypoint's primary pass.
List<WaypointPass> waypointPasses(
  GeoJsonGeometry? geometry,
  List<ProfileWaypoint> waypoints,
) {
  final legs = walkLegs(linesOf(geometry));
  // Every distance each waypoint could stand at, ascending.
  final candidates = [
    for (final waypoint in waypoints)
      switch (waypoint) {
        ProfileWaypointAtDistance(:final distance) => [
          if (!distance.isNaN) distance,
        ],
        ProfileWaypointAtPosition(:final position) => _positionCandidates(
          legs,
          position,
        ),
        // The family holds the two kinds alone, and `base` keeps it so.
        _ => const <double>[],
      },
  ];

  // The forward sweep: how far the itinerary has been read to, so a waypoint
  // listed after another cannot be placed before it while it has a later pass
  // to take.
  final primaries = List<double?>.filled(waypoints.length, null);
  var reached = double.negativeInfinity;
  for (var index = 0; index < waypoints.length; index++) {
    final list = candidates[index];
    if (list.isEmpty) continue;
    final primary = list.firstWhere(
      (distance) => distance >= reached,
      orElse: () => list.last,
    );
    primaries[index] = primary;
    reached = math.max(reached, primary);
  }
  final claimed = primaries.whereType<double>().toList();

  final placed = <_Placement>[];
  for (var index = 0; index < waypoints.length; index++) {
    final primary = primaries[index];
    if (primary == null) continue;
    placed.add(_Placement(index, primary, isPrimary: true));
    for (final distance in candidates[index]) {
      if (distance != primary &&
          !claimed.any(
            (taken) => (taken - distance).abs() <= waypointProximityMeters,
          )) {
        placed.add(_Placement(index, distance, isPrimary: false));
      }
    }
  }

  // A stable order: by distance, then by the order the waypoints are listed.
  placed.sort((a, b) {
    final byDistance = a.distance.compareTo(b.distance);
    return byDistance != 0 ? byDistance : a.waypoint.compareTo(b.waypoint);
  });
  final passes = <String, int>{};
  return [
    for (final placement in placed)
      _keyed(placement, waypoints[placement.waypoint].id, passes),
  ];
}

/// The distances a waypoint given at [position] could stand at, ascending:
/// every close pass, or its nearest approach within the belonging radius
/// where it has none.
List<double> _positionCandidates(List<WalkedLeg> legs, List<double> position) {
  var passes = markerPasses(legs, position, waypointProximityMeters);
  if (passes.isEmpty) {
    // The radius says how many times the line passes a place, not whether it
    // is one of its own: a place with no pass stands at its nearest approach.
    MarkerPass? nearest;
    for (final pass in markerPasses(legs, position, waypointBelongingMeters)) {
      final held = nearest;
      if (held == null || pass.meters < held.meters) nearest = pass;
    }
    passes = [?nearest];
  }
  return [for (final pass in passes) pass.distance]..sort();
}

/// [placement] keyed `id#pass`, counting [id]'s passes in [passes].
WaypointPass _keyed(_Placement placement, String id, Map<String, int> passes) {
  final pass = passes[id] ?? 0;
  passes[id] = pass + 1;
  return WaypointPass(
    '$id#$pass',
    placement.waypoint,
    placement.distance,
    isPrimary: placement.isPrimary,
  );
}

/// One placement before it is keyed: the waypoint's place in the list, its
/// distance, and whether it is the waypoint's primary pass.
final class _Placement {
  const _Placement(this.waypoint, this.distance, {required this.isPrimary});

  final int waypoint;
  final double distance;
  final bool isPrimary;
}
