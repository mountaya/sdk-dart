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
import 'surface_type.dart';

/// A coordinate index range with an associated surface type.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SurfaceInfo {
  /// Creates a `SurfaceInfo` from the properties it is given.
  const SurfaceInfo({this.fromIndex, this.toIndex, this.value});

  /// Start index in the coordinates array (inclusive).
  final core.int? fromIndex;

  /// End index in the coordinates array (inclusive).
  final core.int? toIndex;

  /// Surface type for this coordinate range.
  final SurfaceType? value;

  /// Reads a `SurfaceInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SurfaceInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return SurfaceInfo(
      fromIndex: wire.fieldOrNull(map, 'fromIndex', wire.integer),
      toIndex: wire.fieldOrNull(map, 'toIndex', wire.integer),
      value: wire.fieldOrNull(map, 'value', SurfaceType.fromJson),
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
      (other is SurfaceInfo &&
          other.fromIndex == fromIndex &&
          other.toIndex == toIndex &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([fromIndex, toIndex, value]);
}
