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
import 'osm_type.dart';

/// Reference to an OpenStreetMap feature with the matched tag.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class OSMRef {
  /// Creates an `OSMRef` from the properties it is given.
  const OSMRef({this.id, this.type, this.key, this.value});

  /// OpenStreetMap identifier of the feature.
  final core.String? id;

  /// Primitive kind of the feature: node, way, or relation.
  final OSMType? type;

  /// Matched OSM tag key. Example: "place" or "highway".
  final core.String? key;

  /// Matched OSM tag value. Example: "city" or "residential".
  final core.String? value;

  /// Reads an `OSMRef` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static OSMRef fromJson(core.Object? json) {
    final map = wire.object(json);
    return OSMRef(
      id: wire.fieldOrNull(map, 'id', wire.string),
      type: wire.fieldOrNull(map, 'type', OSMType.fromJson),
      key: wire.fieldOrNull(map, 'key', wire.string),
      value: wire.fieldOrNull(map, 'value', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': ?id,
    'type': ?type,
    'key': ?key,
    'value': ?value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OSMRef &&
          other.id == id &&
          other.type == type &&
          other.key == key &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([id, type, key, value]);
}
