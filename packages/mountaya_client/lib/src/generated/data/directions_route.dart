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

import '../../geojson/contracts/geojson.dart' as rfc7946;
import '../wire.dart' as wire;
import 'avoidance_outcome.dart';
import 'directions_step.dart';
import 'elevation_summary.dart';
import 'geometry_analysis.dart';

/// A single computed route with distance, duration, elevation, geometry, and
/// analysis.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class DirectionsRoute {
  /// Creates a `DirectionsRoute` from the properties it is given.
  const DirectionsRoute({
    this.distance,
    this.duration,
    this.elevation,
    this.geometry,
    this.analysis,
    this.avoidance,
    this.summary,
    this.steps,
  });

  /// Total route distance in meters, measured as the planimetric great-circle
  /// length of the geometry field, with elevation ignored. Example: 15200.0 for
  /// a 15.2 km route.
  final core.double? distance;

  /// Estimated route duration in seconds, computed over the terrain the route
  /// crosses rather than over its distance: the model charges for grade,
  /// surface and trail difficulty edge by edge, anchored on the requested
  /// `speed` (or the activity default) as the pace on level ground. Integrating
  /// `analysis.speedInfo` over the geometry reproduces this number exactly.
  /// Example: 18720.0 for a 5h12m route.
  final core.double? duration;

  /// Elevation summary including altitude bounds, total gain/loss, and gradient
  /// extremes.
  final ElevationSummary? elevation;

  /// GeoJSON geometry representing the route path.
  final rfc7946.GeoJsonGeometry? geometry;

  /// Surface and way type analysis for the route geometry, including the
  /// `advisories` naming any tollway or access-restricted way it crosses.
  final GeometryAnalysis? analysis;

  /// What the request's `avoid` list achieved for this route. NOT_REQUESTED
  /// when none was given.
  final AvoidanceOutcome? avoidance;

  /// Human-readable route summary. Example: "15.2 km, ~4h12m, +720m / -430m
  /// elevation, 62% path, 28% track."
  final core.String? summary;

  /// Turn-by-turn direction steps along the route, in travel order.
  final core.List<DirectionsStep>? steps;

  /// Reads a `DirectionsRoute` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static DirectionsRoute fromJson(core.Object? json) {
    final map = wire.object(json);
    return DirectionsRoute(
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      elevation: wire.fieldOrNull(map, 'elevation', ElevationSummary.fromJson),
      geometry: wire.fieldOrNull(map, 'geometry', wire.geometry),
      analysis: wire.fieldOrNull(map, 'analysis', GeometryAnalysis.fromJson),
      avoidance: wire.fieldOrNull(map, 'avoidance', AvoidanceOutcome.fromJson),
      summary: wire.fieldOrNull(map, 'summary', wire.string),
      steps: wire.fieldOrNull(
        map,
        'steps',
        wire.listOf(DirectionsStep.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'distance': ?distance,
    'duration': ?duration,
    'elevation': ?elevation?.toJson(),
    'geometry': ?geometry?.toJson(),
    'analysis': ?analysis?.toJson(),
    'avoidance': ?avoidance,
    'summary': ?summary,
    'steps': ?wire.orNull(steps, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is DirectionsRoute &&
          other.distance == distance &&
          other.duration == duration &&
          other.elevation == elevation &&
          other.geometry == geometry &&
          other.analysis == analysis &&
          other.avoidance == avoidance &&
          other.summary == summary &&
          wire.same(other.steps, steps));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    distance,
    duration,
    elevation,
    geometry,
    analysis,
    avoidance,
    summary,
    wire.hashOf(steps),
  ]);
}
