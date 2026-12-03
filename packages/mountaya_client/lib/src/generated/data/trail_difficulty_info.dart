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
