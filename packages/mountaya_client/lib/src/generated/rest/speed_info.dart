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

/// A coordinate index range with an associated travel speed in km/h. This is
/// the RESOLVED speed the travel-time model computed for that stretch from the
/// flat pace and the ground it crosses, not the flat pace itself.
final class SpeedInfo {
  /// Creates a `SpeedInfo` from the properties it is given.
  const SpeedInfo({
    required this.from_index,
    required this.to_index,
    required this.value,
  });

  /// Start index in the route coordinates array (inclusive).
  final core.int from_index;

  /// End index in the route coordinates array (inclusive).
  final core.int to_index;

  /// Travel speed in km/h over this stretch. Always positive. Slower than the
  /// flat pace on a climb, faster on a descent, and reduced further by a coarse
  /// surface or a technical trail.
  final core.double value;

  /// Reads a `SpeedInfo` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static SpeedInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return SpeedInfo(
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
      (other is SpeedInfo &&
          other.from_index == from_index &&
          other.to_index == to_index &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([from_index, to_index, value]);
}
