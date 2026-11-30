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

/// Which itinerary to read.
///
/// The identifier is the only input: the whole itinerary is returned with its
/// ordered segments and waypoints, and there is no field selection or windowing
/// to declare here. An id you may not read answers NOT_FOUND rather than
/// FORBIDDEN, so an unknown id and an inaccessible one are indistinguishable by
/// design.
final class ItineraryInput {
  /// Creates an `ItineraryInput` from the properties it is given.
  const ItineraryInput({required this.id});

  /// Identifier of the itinerary to read, a UUID in its canonical form of 36
  /// characters with four hyphens. Any other value, the nil UUID included, is
  /// refused with VALIDATION_FAILED at ["input", "id"]. Example:
  /// "0b6d1a4e-6d3f-4f7a-9c2e-1f0a5b8c3d21".
  final core.String id;

  /// Reads an `ItineraryInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ItineraryInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return ItineraryInput(id: wire.field(map, 'id', wire.string));
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ItineraryInput && other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([id]);
}
