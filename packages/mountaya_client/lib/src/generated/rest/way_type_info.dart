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
import 'way_type.dart';

/// A coordinate index range with an associated way type.
final class WayTypeInfo {
  /// Creates a `WayTypeInfo` from the properties it is given.
  const WayTypeInfo({
    required this.from_index,
    required this.to_index,
    required this.value,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// The kind of way carrying this stretch of the geometry.
  final WayType value;

  /// Reads a `WayTypeInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WayTypeInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return WayTypeInfo(
      from_index: wire.field(map, 'from_index', wire.integer),
      to_index: wire.field(map, 'to_index', wire.integer),
      value: wire.field(map, 'value', WayType.fromJson),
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
      (other is WayTypeInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([from_index, to_index, value]);
}
