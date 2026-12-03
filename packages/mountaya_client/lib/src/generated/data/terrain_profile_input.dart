// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Input for a terrain profile along a geometry.
final class TerrainProfileInput {
  /// Creates a `TerrainProfileInput` from the properties it is given.
  const TerrainProfileInput({required this.coordinates, this.spacingMeters});

  /// Ordered list of [longitude, latitude] coordinate pairs forming the
  /// geometry (WGS 84). Between 2 and 10,000 positions; any other count is
  /// VALIDATION_FAILED at ["input", "coordinates"]. Each is exactly two
  /// numbers, a longitude between -180 and 180 and a latitude between -90 and
  /// 90, and one that is not is VALIDATION_FAILED at ["input", "coordinates",
  /// i]. The line, measured along its positions, is at most 500 km long, and
  /// its samples fall in at most 256 distinct elevation tiles at zoom 14,
  /// counted from the laid-out samples before any is fetched; a line past
  /// either is VALIDATION_FAILED at ["input", "coordinates"], before any
  /// elevation is read. Example: [[6.8667, 45.9195], [6.8712, 45.9231],
  /// [6.8790, 45.9160]] (a short trail segment).
  final core.List<core.List<core.double>> coordinates;

  /// Target sampling interval along the geometry in meters. Must be between 10
  /// and 1000 (VALIDATION_FAILED at ["input", "spacingMeters"] otherwise).
  ///
  /// It is a target, not a guarantee, in both directions. Every input vertex is
  /// retained, so the interval across a bend is SHORTER; and a line long enough
  /// to need more than 2,000 samples between its vertices is sampled at a
  /// coarser interval, so one profile holds at most 12,000 samples. Read each
  /// sample's own distanceMeters rather than assuming the interval.
  final core.double? spacingMeters;

  /// Reads a `TerrainProfileInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainProfileInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainProfileInput(
      coordinates: wire.field(
        map,
        'coordinates',
        wire.listOf(wire.listOf(wire.number)),
      ),
      spacingMeters: wire.fieldOrNull(map, 'spacingMeters', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'coordinates': coordinates,
    'spacingMeters': ?spacingMeters,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainProfileInput &&
          wire.same(other.coordinates, coordinates) &&
          other.spacingMeters == spacingMeters);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(coordinates), spacingMeters]);
}
