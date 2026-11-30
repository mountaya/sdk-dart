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
import 'trail_difficulty_type.dart';

/// A coordinate index range with an associated trail difficulty.
final class TrailDifficultyInfo {
  /// Creates a `TrailDifficultyInfo` from the properties it is given.
  const TrailDifficultyInfo({
    required this.from_index,
    required this.to_index,
    required this.value,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// The difficulty grade over this stretch of the geometry, on the scale the
  /// itinerary's activity is graded by.
  final TrailDifficultyType value;

  /// Reads a `TrailDifficultyInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TrailDifficultyInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return TrailDifficultyInfo(
      from_index: wire.field(map, 'from_index', wire.integer),
      to_index: wire.field(map, 'to_index', wire.integer),
      value: wire.field(map, 'value', TrailDifficultyType.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'from_index': from_index,
    'to_index': to_index,
    'value': value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TrailDifficultyInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([from_index, to_index, value]);
}
