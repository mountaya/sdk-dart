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
import 'activity_slug.dart';
import 'way.dart';

/// Result of the ways target.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaysResult {
  /// Creates a `WaysResult` from the properties it is given.
  const WaysResult({this.count, this.ways, this.activityApplied});

  /// Number of ways returned: the length of `ways`, at most `limit`.
  final core.int? count;

  /// List of named ways ordered by relevance.
  final core.List<Way>? ways;

  /// Activity slug used to filter the ways, echoed back when one was supplied
  /// in the input. Null when no activity filter was applied.
  final ActivitySlug? activityApplied;

  /// Reads a `WaysResult` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static WaysResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaysResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      ways: wire.fieldOrNull(map, 'ways', wire.listOf(Way.fromJson)),
      activityApplied: wire.fieldOrNull(
        map,
        'activityApplied',
        ActivitySlug.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'ways': ?wire.orNull(ways, (v0) => [for (final e0 in v0) e0.toJson()]),
    'activityApplied': ?activityApplied,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaysResult &&
          other.count == count &&
          wire.same(other.ways, ways) &&
          other.activityApplied == activityApplied);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([count, wire.hashOf(ways), activityApplied]);
}
