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
import 'conflict_metadata.dart';

/// Response metadata returned when updating an itinerary results in a name
/// conflict. Carries the identifier of the existing itinerary that conflicts
/// with the requested name.
final class ResponseMetadataPatchItinerary {
  /// Creates a `ResponseMetadataPatchItinerary` from the properties it is
  /// given.
  const ResponseMetadataPatchItinerary({required this.itinerary});

  /// The itinerary whose name conflicted, so a client can read it back and
  /// decide what to call this one rather than guess which one collided. Present
  /// on a 409 and on nothing else.
  final ConflictMetadata itinerary;

  /// Reads a `ResponseMetadataPatchItinerary` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ResponseMetadataPatchItinerary fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataPatchItinerary(
      itinerary: wire.field(map, 'itinerary', ConflictMetadata.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'itinerary': itinerary.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPatchItinerary && other.itinerary == itinerary);

  @core.override
  core.int get hashCode => core.Object.hashAll([itinerary]);
}
