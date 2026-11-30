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

/// Parameters for repositioning one itinerary within a collection. Other
/// members shift to close the gap the move leaves behind.
final class CollectionItineraryUpdateParams {
  /// Creates a `CollectionItineraryUpdateParams` from the properties it is
  /// given.
  const CollectionItineraryUpdateParams({required this.position});

  /// Zero-based display order of the itinerary within the collection, between 0
  /// and 9999. A position beyond the last slot is clamped to it.
  final core.int position;

  /// Reads a `CollectionItineraryUpdateParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static CollectionItineraryUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionItineraryUpdateParams(
      position: wire.field(map, 'position', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'position': position};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionItineraryUpdateParams && other.position == position);

  @core.override
  core.int get hashCode => core.Object.hashAll([position]);
}
