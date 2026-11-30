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

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The former value of each field an `itinerary.segment.converted` event's
/// change moved, as its `data.previous_attributes` carries them, each typed as
/// `ItinerarySegmentEventObject` types it.
final class ItinerarySegmentConvertedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const ItinerarySegmentConvertedPreviousAttributes({
    this.mode,
    this.moved = const {},
  });

  /// How the segment is drawn once this change was made.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final rest_schema.SegmentMode? mode;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static ItinerarySegmentConvertedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return ItinerarySegmentConvertedPreviousAttributes(
      mode: wire.fieldOrNull(map, 'mode', rest_schema.SegmentMode.fromJson),
      moved: wire.keysOf(map, ['mode']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('mode')) 'mode': mode,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItinerarySegmentConvertedPreviousAttributes &&
          other.mode == mode &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode => core.Object.hashAll([mode, wire.hashOf(moved)]);
}
