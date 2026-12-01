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

/// Input for a point terrain query.
final class TerrainSamplesInput {
  /// Creates a `TerrainSamplesInput` from the properties it is given.
  const TerrainSamplesInput({required this.locations});

  /// Locations as [longitude, latitude] coordinate pairs (WGS 84). Example:
  /// [[6.8712, 45.9231], [6.7991, 45.8915]] (Chamonix, Les Houches). Must
  /// contain between 1 and 100 locations; any other count is VALIDATION_FAILED
  /// at ["input", "locations"]. Each is exactly two numbers, a longitude
  /// between -180 and 180 and a latitude between -90 and 90, and one that is
  /// not is VALIDATION_FAILED at ["input", "locations", i]. The locations fall
  /// in at most 256 distinct elevation tiles at zoom 14, counted before any is
  /// fetched, and more is VALIDATION_FAILED at ["input", "locations"]; the 100
  /// locations a query may carry reach at most 100.
  final core.List<core.List<core.double>> locations;

  /// Reads a `TerrainSamplesInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainSamplesInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainSamplesInput(
      locations: wire.field(
        map,
        'locations',
        wire.listOf(wire.listOf(wire.number)),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'locations': locations};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainSamplesInput && wire.same(other.locations, locations));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(locations)]);
}
