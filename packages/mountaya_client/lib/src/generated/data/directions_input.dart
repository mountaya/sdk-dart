// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity_slug.dart';
import 'route_hazard.dart';

/// Input for computing directions between waypoints.
final class DirectionsInput {
  /// Creates a `DirectionsInput` from the properties it is given.
  const DirectionsInput({
    required this.activity,
    required this.waypoints,
    this.speed,
    this.avoid,
  });

  /// Activity to use for routing.
  final ActivitySlug activity;

  /// Ordered list of waypoints as [longitude, latitude] coordinate pairs (WGS
  /// 84). Must contain between 2 and 45 waypoints, and the straight-line
  /// polyline through them, waypoint to waypoint, may be at most 100 km long;
  /// either refusal is VALIDATION_FAILED at ["input", "waypoints"]. Each
  /// waypoint is exactly two numbers, a longitude between -180 and 180 and a
  /// latitude between -90 and 90, and one that is not is VALIDATION_FAILED at
  /// ["input", "waypoints", i]. The count, the length and `speed` are checked
  /// before any single waypoint, so an out-of-range waypoint that stretches the
  /// polyline past 100 km is first reported at ["input", "waypoints"]. Prefer
  /// the fewest waypoints that pin the intended route.
  ///
  /// A waypoint that no routable way reaches for the activity, or waypoints no
  /// route connects, is refused with VALIDATION_FAILED at ["input",
  /// "waypoints"]. A request within the 100 km bound on the waypoints' line
  /// that the routing engine still measures past it is VALIDATION_FAILED at
  /// ["input"], and its message is the engine's own, in English whatever the
  /// Accept-Language header asks for. Those are the routing engine's only
  /// answers that are the caller's to fix: any other failure of the engine, its
  /// refusal of a parameter this API built included, is INTERNAL_ERROR.
  /// Example: [[6.8712, 45.9231], [6.9271, 45.9822]] (Chamonix to Argentière).
  final core.List<core.List<core.double>> waypoints;

  /// Travel speed in km/h on LEVEL ground, a finite number greater than 0
  /// (anything else, NaN and Infinity included, is VALIDATION_FAILED at
  /// ["input", "speed"]). When provided, it replaces the selected activity's
  /// default as the flat pace the travel-time model starts from.
  ///
  /// It is not the speed the route is travelled at: the model resolves a speed
  /// per stretch from this pace and the ground (slower on a climb, faster on a
  /// descent, and slower again over a coarse surface or a technical trail),
  /// caps each stretch at the activity's maximum speed (see SpeedInfo), and
  /// integrates the duration over that. Read `analysis.speedInfo` for what each
  /// stretch resolved to. While no stretch reaches that cap, duration is
  /// inversely proportional to this figure, so halving it doubles the duration.
  /// Example: 4.5 for hiking, 25.0 for road cycling.
  final core.double? speed;

  /// Hazards to route around. Omitted or empty routes normally.
  ///
  /// Naming a hazard costs a second routing round-trip only when the first
  /// route actually crosses it. Avoidance is best-effort: read `avoidance` on
  /// the result to learn whether it was applied, and the analysis `advisories`
  /// to learn what the returned route still crosses. A waypoint placed ON a
  /// hazardous way cannot be routed around and yields `NO_ROUTE`. A re-route
  /// that fails on Mountaya's side keeps the first route as `NO_ROUTE` too, and
  /// the field then carries an INTERNAL_ERROR entry in `errors` beside its
  /// data; such a request is recorded as a failure (5xx), so it counts toward
  /// neither the monthly allowance nor an invoice.
  ///
  /// Routing around a hazard needs the per-stretch hazard data the routing
  /// engine returns with a route, and a SKI_TOURING, CROSS_COUNTRY_SKIING or
  /// SNOWSHOE_WALKING route carries none. For those three, `avoidance` is
  /// always NOT_NEEDED and the advisories alone report what the route crosses.
  final core.List<RouteHazard>? avoid;

  /// Reads a `DirectionsInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static DirectionsInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return DirectionsInput(
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      waypoints: wire.field(
        map,
        'waypoints',
        wire.listOf(wire.listOf(wire.number)),
      ),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
      avoid: wire.fieldOrNull(map, 'avoid', wire.listOf(RouteHazard.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity': activity,
    'waypoints': waypoints,
    'speed': ?speed,
    'avoid': ?avoid,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is DirectionsInput &&
          other.activity == activity &&
          wire.same(other.waypoints, waypoints) &&
          other.speed == speed &&
          wire.same(other.avoid, avoid));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity,
    wire.hashOf(waypoints),
    speed,
    wire.hashOf(avoid),
  ]);
}
