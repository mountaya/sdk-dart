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

/// Input for a gridded terrain query over an area.
final class TerrainGridInput {
  /// Creates a `TerrainGridInput` from the properties it is given.
  const TerrainGridInput({required this.bbox, this.cols, this.rows});

  /// [minLongitude, minLatitude, maxLongitude, maxLatitude] bounding box to
  /// sample: exactly four values, each minimum strictly below its maximum, both
  /// corners valid coordinates, and an area of at most 100 km². A box that
  /// breaks any of these is VALIDATION_FAILED at or below ["input", "bbox"].
  /// The grid's cells also fall in at most 256 distinct elevation tiles at zoom
  /// 14, counted from the laid-out cells before any is fetched, and more is
  /// VALIDATION_FAILED at ["input", "bbox"]. A tile's ground shrinks toward the
  /// poles, so a full 64 by 64 grid over 100 km² fits up to about 70 degrees of
  /// latitude, and nearer the poles needs a smaller box or fewer cells.
  /// Example: [6.81, 45.90, 6.87, 45.94] (the Aiguille du Midi cirque).
  final core.List<core.double> bbox;

  /// Number of grid columns. Must be between 2 and 64 (VALIDATION_FAILED at
  /// ["input", "cols"] otherwise).
  final core.int? cols;

  /// Number of grid rows. Must be between 2 and 64 (VALIDATION_FAILED at
  /// ["input", "rows"] otherwise).
  final core.int? rows;

  /// Reads a `TerrainGridInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainGridInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainGridInput(
      bbox: wire.field(map, 'bbox', wire.listOf(wire.number)),
      cols: wire.fieldOrNull(map, 'cols', wire.integer),
      rows: wire.fieldOrNull(map, 'rows', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'bbox': bbox,
    'cols': ?cols,
    'rows': ?rows,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainGridInput &&
          wire.same(other.bbox, bbox) &&
          other.cols == cols &&
          other.rows == rows);

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(bbox), cols, rows]);
}
