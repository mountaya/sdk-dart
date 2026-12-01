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

/// Metadata returned with a 409 Conflict response. Contains the identifier of
/// what the write conflicted with: the existing resource that already carries
/// the name it asked for, or, on a write refused for a soft lock, the member
/// holding that lock.
final class ConflictMetadata {
  /// Creates a `ConflictMetadata` from the properties it is given.
  const ConflictMetadata({required this.id});

  /// Identifier of the conflicting resource, or of the member holding the lock.
  /// The response metadata that carries it says which.
  final core.String id;

  /// Reads a `ConflictMetadata` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ConflictMetadata fromJson(core.Object? json) {
    final map = wire.object(json);
    return ConflictMetadata(id: wire.field(map, 'id', wire.string));
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ConflictMetadata && other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([id]);
}
