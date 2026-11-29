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
import 'terrain_sample.dart';

/// Result of a gridded terrain query over an area.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class TerrainGridResult {
  /// Creates a `TerrainGridResult` from the properties it is given.
  const TerrainGridResult({
    this.count,
    this.coveredCount,
    this.zoom,
    this.resolutionMeters,
    this.cols,
    this.rows,
    this.cells,
  });

  /// Total number of cells returned (cols * rows).
  final core.int? count;

  /// Number of cells that fall inside DEM coverage. Weight any average by this
  /// rather than by count.
  final core.int? coveredCount;

  /// Zoom level of the sampled DEM tiles, so a result can be reproduced
  /// exactly. A standard Web Mercator XYZ zoom, chosen by the server rather
  /// than the caller: every request samples at the same zoom, the deepest the
  /// elevation source serves, so two answers about the same ground are always
  /// comparable. Treat it as reported, not requested.
  final core.int? zoom;

  /// Ground resolution of one DEM pixel in meters, measured at the first
  /// sample's latitude. It varies with latitude, so over a result spanning a
  /// wide range of latitudes it describes the first sample's ground rather than
  /// every sample's.
  final core.double? resolutionMeters;

  /// Number of grid columns.
  final core.int? cols;

  /// Number of grid rows.
  final core.int? rows;

  /// Grid cells in row-major order: the cell at (col, row) is at index row *
  /// cols + col. Row 0 runs along the northern edge of the box and column 0
  /// along its western edge, and each cell is read at its centre rather than at
  /// a corner.
  final core.List<TerrainSample>? cells;

  /// Reads a `TerrainGridResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TerrainGridResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainGridResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      coveredCount: wire.fieldOrNull(map, 'coveredCount', wire.integer),
      zoom: wire.fieldOrNull(map, 'zoom', wire.integer),
      resolutionMeters: wire.fieldOrNull(map, 'resolutionMeters', wire.number),
      cols: wire.fieldOrNull(map, 'cols', wire.integer),
      rows: wire.fieldOrNull(map, 'rows', wire.integer),
      cells: wire.fieldOrNull(
        map,
        'cells',
        wire.listOf(TerrainSample.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'coveredCount': ?coveredCount,
    'zoom': ?zoom,
    'resolutionMeters': ?resolutionMeters,
    'cols': ?cols,
    'rows': ?rows,
    'cells': ?wire.orNull(cells, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainGridResult &&
          other.count == count &&
          other.coveredCount == coveredCount &&
          other.zoom == zoom &&
          other.resolutionMeters == resolutionMeters &&
          other.cols == cols &&
          other.rows == rows &&
          wire.same(other.cells, cells));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    count,
    coveredCount,
    zoom,
    resolutionMeters,
    cols,
    rows,
    wire.hashOf(cells),
  ]);
}
