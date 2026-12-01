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
import 'road_access_restriction_type.dart';

/// A coordinate index range with the access restrictions that apply to it.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class RoadAccessRestrictionInfo {
  /// Creates a `RoadAccessRestrictionInfo` from the properties it is given.
  const RoadAccessRestrictionInfo({this.fromIndex, this.toIndex, this.values});

  /// Start index in the coordinates array (inclusive).
  final core.int? fromIndex;

  /// End index in the coordinates array (inclusive).
  final core.int? toIndex;

  /// Every access restriction tagged on this coordinate range, for the
  /// activity's mode of travel. A way can carry several at once. Never empty: a
  /// range with no restriction is not reported at all.
  final core.List<RoadAccessRestrictionType>? values;

  /// Reads a `RoadAccessRestrictionInfo` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static RoadAccessRestrictionInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return RoadAccessRestrictionInfo(
      fromIndex: wire.fieldOrNull(map, 'fromIndex', wire.integer),
      toIndex: wire.fieldOrNull(map, 'toIndex', wire.integer),
      values: wire.fieldOrNull(
        map,
        'values',
        wire.listOf(RoadAccessRestrictionType.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'fromIndex': ?fromIndex,
    'toIndex': ?toIndex,
    'values': ?values,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is RoadAccessRestrictionInfo &&
          other.fromIndex == fromIndex &&
          other.toIndex == toIndex &&
          wire.same(other.values, values));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([fromIndex, toIndex, wire.hashOf(values)]);
}
