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

/// A coordinate index range with an associated slope angle in degrees.
final class SlopeInfo {
  /// Creates a `SlopeInfo` from the properties it is given.
  const SlopeInfo({
    required this.from_index,
    required this.to_index,
    required this.value,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// Slope angle in degrees. Positive values indicate uphill, negative values
  /// indicate downhill.
  final core.double value;

  /// Reads a `SlopeInfo` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static SlopeInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return SlopeInfo(
      from_index: wire.field(map, 'from_index', wire.integer),
      to_index: wire.field(map, 'to_index', wire.integer),
      value: wire.field(map, 'value', wire.number),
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
      (other is SlopeInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([from_index, to_index, value]);
}
