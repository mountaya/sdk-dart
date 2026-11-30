// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The former value of each field an `itinerary.segment_group.updated` event's
/// change moved, as its `data.previous_attributes` carries them, each typed as
/// `ItinerarySegmentGroupEventObject` types it.
final class ItinerarySegmentGroupUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const ItinerarySegmentGroupUpdatedPreviousAttributes({
    this.name,
    this.color,
    this.moved = const {},
  });

  /// The segment group's name.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? name;

  /// The group's colour, six lowercase hexadecimal digits after `#`.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? color;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static ItinerarySegmentGroupUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return ItinerarySegmentGroupUpdatedPreviousAttributes(
      name: wire.fieldOrNull(map, 'name', wire.string),
      color: wire.fieldOrNull(map, 'color', wire.string),
      moved: wire.keysOf(map, ['name', 'color']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('name')) 'name': name,
    if (moved.contains('color')) 'color': color,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegmentGroupUpdatedPreviousAttributes &&
          other.name == name &&
          other.color == color &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([name, color, wire.hashOf(moved)]);
}
