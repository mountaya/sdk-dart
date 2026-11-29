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
import 'response_metadata_created_part_created.dart';

/// What a write that created a part of an itinerary created, at
/// `extensions.metadata` of its `201`. The answer's `data` is the whole
/// itinerary, as every write to one answers it, so this is how a client finds
/// the part it just made without searching for it; `Location` names the same
/// part.
final class ResponseMetadataCreatedPart {
  /// Creates a `ResponseMetadataCreatedPart` from the properties it is given.
  const ResponseMetadataCreatedPart({required this.created});

  /// The part created.
  final ResponseMetadataCreatedPartCreated created;

  /// Reads a `ResponseMetadataCreatedPart` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ResponseMetadataCreatedPart fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataCreatedPart(
      created: wire.field(
        map,
        'created',
        ResponseMetadataCreatedPartCreated.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'created': created.toJson()};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataCreatedPart && other.created == created);

  @core.override
  core.int get hashCode => core.Object.hashAll([created]);
}
