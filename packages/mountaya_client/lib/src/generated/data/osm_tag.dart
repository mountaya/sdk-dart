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

/// A single OpenStreetMap tag attached to a feature.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class OSMTag {
  /// Creates an `OSMTag` from the properties it is given.
  const OSMTag({this.key, this.value});

  /// OSM tag key. Example: "ele" or "name:fr".
  final core.String? key;

  /// OSM tag value. Example: "4810" or "Mont Blanc".
  final core.String? value;

  /// Reads an `OSMTag` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static OSMTag fromJson(core.Object? json) {
    final map = wire.object(json);
    return OSMTag(
      key: wire.fieldOrNull(map, 'key', wire.string),
      value: wire.fieldOrNull(map, 'value', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'key': ?key,
    'value': ?value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OSMTag && other.key == key && other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([key, value]);
}
