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
import 'road_access_restriction_type.dart';

/// A coordinate index range with the access restrictions tagged on the ways it
/// follows.
final class RoadAccessInfo {
  /// Creates a `RoadAccessInfo` from the properties it is given.
  const RoadAccessInfo({
    required this.from_index,
    required this.to_index,
    required this.values,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// Every access restriction tagged on this stretch, for the activity's mode
  /// of travel. A way can carry several at once. Never empty: a stretch with no
  /// restriction is not listed at all.
  final core.List<RoadAccessRestrictionType> values;

  /// Reads a `RoadAccessInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static RoadAccessInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return RoadAccessInfo(
      from_index: wire.field(map, 'from_index', wire.integer),
      to_index: wire.field(map, 'to_index', wire.integer),
      values: wire.field(
        map,
        'values',
        wire.listOf(RoadAccessRestrictionType.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'from_index': from_index,
    'to_index': to_index,
    'values': values,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is RoadAccessInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          wire.same(other.values, values));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([from_index, to_index, wire.hashOf(values)]);
}
