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
import 'trail_difficulty_type.dart';

/// A coordinate index range with an associated trail difficulty.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class TrailDifficultyInfo {
  /// Creates a `TrailDifficultyInfo` from the properties it is given.
  const TrailDifficultyInfo({this.fromIndex, this.toIndex, this.value});

  /// Start index in the coordinates array (inclusive).
  final core.int? fromIndex;

  /// End index in the coordinates array (inclusive).
  final core.int? toIndex;

  /// Trail difficulty for this coordinate range, on the scale matching the
  /// activity.
  final TrailDifficultyType? value;

  /// Reads a `TrailDifficultyInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TrailDifficultyInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return TrailDifficultyInfo(
      fromIndex: wire.fieldOrNull(map, 'fromIndex', wire.integer),
      toIndex: wire.fieldOrNull(map, 'toIndex', wire.integer),
      value: wire.fieldOrNull(map, 'value', TrailDifficultyType.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'fromIndex': ?fromIndex,
    'toIndex': ?toIndex,
    'value': ?value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TrailDifficultyInfo &&
          other.fromIndex == fromIndex &&
          other.toIndex == toIndex &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([fromIndex, toIndex, value]);
}
