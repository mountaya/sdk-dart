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
import 'directions_step.dart';
import 'elevation_summary.dart';
import 'geometry_analysis.dart';

/// A single suggested route candidate with distance, duration, elevation,
/// geometry, and analysis.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SuggestionRoute {
  /// Creates a `SuggestionRoute` from the properties it is given.
  const SuggestionRoute({
    this.distance,
    this.duration,
    this.elevation,
    this.geometry,
    this.analysis,
    this.summary,
    this.steps,
    this.seed,
  });

  /// Total route distance in meters, measured as the planimetric great-circle
  /// length of the geometry field, with elevation ignored. This is measured
  /// from the candidate, so it may differ from the requested target distance.
  final core.double? distance;

  /// Estimated route duration in seconds, computed over the terrain the
  /// candidate crosses rather than over its distance, anchored on the requested
  /// `speed` (or the activity default) as the pace on level ground. Integrating
  /// `analysis.speedInfo` over the geometry reproduces this number exactly.
  final core.double? duration;

  /// Elevation summary including altitude bounds, total gain/loss, and gradient
  /// extremes.
  final ElevationSummary? elevation;

  /// GeoJSON geometry representing the route path.
  final rfc7946.GeoJsonGeometry? geometry;

  /// Surface and way type analysis for the route geometry. Its `advisories`
  /// raise no flag, because a candidate that crosses a tollway or an
  /// access-restricted way is never returned.
  final GeometryAnalysis? analysis;

  /// Human-readable route summary. Example: "20.1 km, ~5h30m, +850m / -850m
  /// elevation, 45% path, 38% track."
  final core.String? summary;

  /// Turn-by-turn direction steps along this candidate, in travel order.
  final core.List<DirectionsStep>? steps;

  /// Seed value used to generate this route candidate. Pass this seed back in
  /// SuggestionsInput.seeds.include to pin this route into a future result, or
  /// in .exclude to filter it out of the fresh candidate pool. Reproducing a
  /// route also requires passing the same start/end/distance/points as the
  /// original request. Mismatched inputs will produce a different route even
  /// with the same seed.
  final core.int? seed;

  /// Reads a `SuggestionRoute` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SuggestionRoute fromJson(core.Object? json) {
    final map = wire.object(json);
    return SuggestionRoute(
      distance: wire.fieldOrNull(map, 'distance', wire.number),
      duration: wire.fieldOrNull(map, 'duration', wire.number),
      elevation: wire.fieldOrNull(map, 'elevation', ElevationSummary.fromJson),
      geometry: wire.fieldOrNull(map, 'geometry', wire.geometry),
      analysis: wire.fieldOrNull(map, 'analysis', GeometryAnalysis.fromJson),
      summary: wire.fieldOrNull(map, 'summary', wire.string),
      steps: wire.fieldOrNull(
        map,
        'steps',
        wire.listOf(DirectionsStep.fromJson),
      ),
      seed: wire.fieldOrNull(map, 'seed', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'distance': ?distance,
    'duration': ?duration,
    'elevation': ?elevation?.toJson(),
    'geometry': ?geometry?.toJson(),
    'analysis': ?analysis?.toJson(),
    'summary': ?summary,
    'steps': ?wire.orNull(steps, (v0) => [for (final e0 in v0) e0.toJson()]),
    'seed': ?seed,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SuggestionRoute &&
          other.distance == distance &&
          other.duration == duration &&
          other.elevation == elevation &&
          other.geometry == geometry &&
          other.analysis == analysis &&
          other.summary == summary &&
          wire.same(other.steps, steps) &&
          other.seed == seed);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    distance,
    duration,
    elevation,
    geometry,
    analysis,
    summary,
    wire.hashOf(steps),
    seed,
  ]);
}
