// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'zone_search_result.dart';

/// Result of the zones target.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class ZonesResult {
  /// Creates a `ZonesResult` from the properties it is given.
  const ZonesResult({this.count, this.zones});

  /// Number of zones returned: the length of `zones`, at most `limit`.
  final core.int? count;

  /// List of zone references ordered by relevance.
  final core.List<ZoneSearchResult>? zones;

  /// Reads a `ZonesResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ZonesResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZonesResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      zones: wire.fieldOrNull(
        map,
        'zones',
        wire.listOf(ZoneSearchResult.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'zones': ?wire.orNull(zones, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZonesResult &&
          other.count == count &&
          wire.same(other.zones, zones));

  @core.override
  core.int get hashCode => core.Object.hashAll([count, wire.hashOf(zones)]);
}
