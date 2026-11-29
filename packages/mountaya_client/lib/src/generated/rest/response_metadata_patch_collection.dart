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
import 'conflict_metadata.dart';

/// Response metadata returned when updating a collection results in a name
/// conflict. Carries the identifier of the existing collection that conflicts
/// with the requested name.
final class ResponseMetadataPatchCollection {
  /// Creates a `ResponseMetadataPatchCollection` from the properties it is
  /// given.
  const ResponseMetadataPatchCollection({required this.collection});

  /// The collection that conflicted, so a client can read it back and reapply
  /// rather than guess which one moved. Present on a 409 and on nothing else.
  final ConflictMetadata collection;

  /// Reads a `ResponseMetadataPatchCollection` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static ResponseMetadataPatchCollection fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataPatchCollection(
      collection: wire.field(map, 'collection', ConflictMetadata.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'collection': collection.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPatchCollection &&
          other.collection == collection);

  @core.override
  core.int get hashCode => core.Object.hashAll([collection]);
}
