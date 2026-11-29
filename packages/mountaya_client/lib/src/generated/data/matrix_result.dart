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

/// Result of a matrix computation.
///
/// These two grids are the only sparse lists in this schema. Everywhere else a
/// list of non-null elements is exactly that; here an inner value may be null,
/// because a pair with no route between it has no number to report. A client
/// that has generalized "lists here are never sparse" will get these wrong, so
/// check each cell before using it.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class MatrixResult {
  /// Creates a `MatrixResult` from the properties it is given.
  const MatrixResult({this.durations, this.distances});

  /// Duration grid in seconds, one row per source and one column per
  /// destination. These are the routing engine's own estimates: they take no
  /// `speed` and do not use the terrain-aware model behind `duration` on
  /// `directions`, `suggestions` and `analyzeGeometry`, so they are not
  /// comparable with it. Null inner values indicate unreachable pairs. Only
  /// present when DURATION metric is requested.
  final core.List<core.List<core.double?>>? durations;

  /// Distance grid in meters, one row per source and one column per
  /// destination: the routing engine's own figures, with no geometry returned
  /// to measure them against. Null inner values indicate unreachable pairs.
  /// Only present when DISTANCE metric is requested.
  final core.List<core.List<core.double?>>? distances;

  /// Reads a `MatrixResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static MatrixResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return MatrixResult(
      durations: wire.fieldOrNull(
        map,
        'durations',
        wire.listOf(wire.listOf(wire.nullableOf(wire.number))),
      ),
      distances: wire.fieldOrNull(
        map,
        'distances',
        wire.listOf(wire.listOf(wire.nullableOf(wire.number))),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'durations': ?durations,
    'distances': ?distances,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is MatrixResult &&
          wire.same(other.durations, durations) &&
          wire.same(other.distances, distances));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(durations), wire.hashOf(distances)]);
}
