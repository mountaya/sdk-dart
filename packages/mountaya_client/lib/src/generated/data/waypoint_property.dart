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
import 'waypoint_property_format.dart';

/// A customer-defined fact about a waypoint, carried as a labelled key-value
/// pair.
///
/// The shape is fixed even though the vocabulary is not: key identifies the
/// field across waypoints so it can be read programmatically, label is what a
/// reader sees, and format says how to present value without inspecting it.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class WaypointProperty {
  /// Creates a `WaypointProperty` from the properties it is given.
  const WaypointProperty({this.key, this.label, this.value, this.format});

  /// Stable lowercase-slug identifier, unique within the waypoint.
  final core.String? key;

  /// Human-readable name of this field, shown to readers.
  final core.String? label;

  /// The field's value, always carried as a string. `format` says how to
  /// interpret it.
  final core.String? value;

  /// How `value` should be rendered; null is equivalent to TEXT.
  final WaypointPropertyFormat? format;

  /// Reads a `WaypointProperty` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointProperty fromJson(core.Object? json) {
    final map = wire.object(json);
    return WaypointProperty(
      key: wire.fieldOrNull(map, 'key', wire.string),
      label: wire.fieldOrNull(map, 'label', wire.string),
      value: wire.fieldOrNull(map, 'value', wire.string),
      format: wire.fieldOrNull(map, 'format', WaypointPropertyFormat.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'key': ?key,
    'label': ?label,
    'value': ?value,
    'format': ?format,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointProperty &&
          other.key == key &&
          other.label == label &&
          other.value == value &&
          other.format == format);

  @core.override
  core.int get hashCode => core.Object.hashAll([key, label, value, format]);
}
