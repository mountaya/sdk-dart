// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'conflict_metadata.dart';

/// Response metadata returned when updating a zone results in a name conflict.
/// Carries the identifier of the existing zone that conflicts with the
/// requested name.
final class ResponseMetadataPatchZone {
  /// Creates a `ResponseMetadataPatchZone` from the properties it is given.
  const ResponseMetadataPatchZone({required this.zone});

  /// The zone whose name conflicted, so a client can read it back and decide
  /// what to call this one rather than guess which one collided. Present on a
  /// 409 and on nothing else.
  final ConflictMetadata zone;

  /// Reads a `ResponseMetadataPatchZone` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ResponseMetadataPatchZone fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataPatchZone(
      zone: wire.field(map, 'zone', ConflictMetadata.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'zone': zone.toJson()};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPatchZone && other.zone == zone);

  @core.override
  core.int get hashCode => core.Object.hashAll([zone]);
}
