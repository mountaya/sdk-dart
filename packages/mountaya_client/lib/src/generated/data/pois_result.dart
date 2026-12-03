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
import 'poi.dart';

/// Result of a points-of-interest query.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class PoisResult {
  /// Creates a `PoisResult` from the properties it is given.
  const PoisResult({this.count, this.pois});

  /// Number of POIs returned: the length of `pois`, at most `limit`.
  final core.int? count;

  /// List of POIs ordered by relevance. A buffered area does not reorder them
  /// by distance: read each one's `distanceMeters`.
  final core.List<POI>? pois;

  /// Reads a `PoisResult` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static PoisResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return PoisResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      pois: wire.fieldOrNull(map, 'pois', wire.listOf(POI.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'pois': ?wire.orNull(pois, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PoisResult &&
          other.count == count &&
          wire.same(other.pois, pois));

  @core.override
  core.int get hashCode => core.Object.hashAll([count, wire.hashOf(pois)]);
}
