// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity_slug.dart';
import 'matrix_metric.dart';

/// Input for computing a time-distance matrix.
final class MatrixInput {
  /// Creates a `MatrixInput` from the properties it is given.
  const MatrixInput({
    required this.activity,
    required this.locations,
    this.sources,
    this.destinations,
    required this.metrics,
  });

  /// Activity to use for routing. BACKCOUNTRY_SKIING has no routing, and
  /// GRAVEL_BIKE and MOUNTAIN_BIKE are unavailable: all three are
  /// VALIDATION_FAILED at ["input", "activity"].
  final ActivitySlug activity;

  /// Locations as [longitude, latitude] coordinate pairs (WGS 84), 2 to 50
  /// (fewer or more is VALIDATION_FAILED at ["input", "locations"]). Each is
  /// exactly two numbers, a longitude between -180 and 180 and a latitude
  /// between -90 and 90, and one that is not is VALIDATION_FAILED at ["input",
  /// "locations", i]. No two locations may lie more than 20 km apart in a
  /// straight line, and a matrix two of whose locations do is VALIDATION_FAILED
  /// at ["input", "locations"]: past that span the routing engine cannot search
  /// between them. A location the routing engine cannot place on the network
  /// answers its pairs null rather than failing, and so does a location on ways
  /// no other location connects to, an enclosed site for one: its pairs with
  /// the rest of the network are null, as no route joins them, and the pairs
  /// between two locations on the same enclosed site are answered. A matrix of
  /// many locations over a dense network, whose search the engine cannot hold
  /// at once, is computed one source at a time and answered exactly as the
  /// whole matrix would have been, recorded as one request with the elements
  /// asked for, null cells included; one holding such an enclosed location
  /// takes a few seconds more, and under load the engine is waited for within
  /// the request's time budget. Any failure of the engine within those bounds
  /// is INTERNAL_ERROR, never the caller's to fix: a ceiling of its own set
  /// below them, or a source whose own search it cannot hold either. Example:
  /// [[6.8694, 45.9237], [6.9271, 45.9822], [6.7997, 45.8906]] (Chamonix,
  /// Argentière, Les Houches).
  final core.List<core.List<core.double>> locations;

  /// Indices of locations to use as sources. When omitted, all locations are
  /// used. At most 50 (more is VALIDATION_FAILED at ["input", "sources"]). Each
  /// must be the index of one of the locations, and one that is not is
  /// VALIDATION_FAILED at ["input", "sources", i]. A repeated index is
  /// accepted. Example: [0] to compute only from the first location to all
  /// others.
  final core.List<core.int>? sources;

  /// Indices of locations to use as destinations. When omitted, all locations
  /// are used. At most 50 (more is VALIDATION_FAILED at ["input",
  /// "destinations"]). Each must be the index of one of the locations, and one
  /// that is not is VALIDATION_FAILED at ["input", "destinations", i]. A
  /// repeated index is accepted. Example: [0] to compute only from all
  /// locations to the first one.
  final core.List<core.int>? destinations;

  /// Metrics to compute. At least one metric is required (an empty list is
  /// VALIDATION_FAILED at ["input", "metrics"]).
  final core.List<MatrixMetric> metrics;

  /// Reads a `MatrixInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static MatrixInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return MatrixInput(
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      locations: wire.field(
        map,
        'locations',
        wire.listOf(wire.listOf(wire.number)),
      ),
      sources: wire.fieldOrNull(map, 'sources', wire.listOf(wire.integer)),
      destinations: wire.fieldOrNull(
        map,
        'destinations',
        wire.listOf(wire.integer),
      ),
      metrics: wire.field(map, 'metrics', wire.listOf(MatrixMetric.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity': activity,
    'locations': locations,
    'sources': ?sources,
    'destinations': ?destinations,
    'metrics': metrics,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is MatrixInput &&
          other.activity == activity &&
          wire.same(other.locations, locations) &&
          wire.same(other.sources, sources) &&
          wire.same(other.destinations, destinations) &&
          wire.same(other.metrics, metrics));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity,
    wire.hashOf(locations),
    wire.hashOf(sources),
    wire.hashOf(destinations),
    wire.hashOf(metrics),
  ]);
}
