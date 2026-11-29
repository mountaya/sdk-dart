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
import 'surface_type.dart';

/// A coordinate index range with an associated surface type.
final class SurfaceInfo {
  /// Creates a `SurfaceInfo` from the properties it is given.
  const SurfaceInfo({
    required this.from_index,
    required this.to_index,
    required this.value,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// The surface underfoot over this stretch of the geometry.
  final SurfaceType value;

  /// Reads a `SurfaceInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SurfaceInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return SurfaceInfo(
      from_index: wire.field(map, 'from_index', wire.integer),
      to_index: wire.field(map, 'to_index', wire.integer),
      value: wire.field(map, 'value', SurfaceType.fromJson),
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
      (other is SurfaceInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([from_index, to_index, value]);
}
