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

/// Parameters for creating a new collection.
final class CollectionCreateParams {
  /// Creates a `CollectionCreateParams` from the properties it is given.
  const CollectionCreateParams({
    this.description,
    required this.is_private,
    required this.name,
    this.organization_id,
  });

  /// Free-text description of the collection, at most 100 characters as sent,
  /// stored with leading and trailing whitespace trimmed. Omit it, or send one
  /// that trims to nothing, to create the collection without one.
  final core.String? description;

  /// Whether the collection is private. A private collection is reached only
  /// with the key of the organization that owns it, so a private personal
  /// collection, owned by no organization, is reached by no key. A public
  /// collection is readable by id, read-only, with any publishable key that
  /// knows its identifier, and it is listed only in its own organization's
  /// listings. A share token reaches only what its link names, and reaches the
  /// collection it names whatever this says. Public never grants editing, which
  /// takes a write role in the owning organization.
  final core.bool is_private;

  /// Display name of the collection, at most 30 characters as sent, and at
  /// least 2 once leading and trailing whitespace is trimmed. Refused with a
  /// `409` when another collection in the organization already carries it.
  /// Names are compared exactly after trimming, case included, so `Alps` and
  /// `alps` are two different names. A name is one line: a tab, a line break or
  /// a line separator between two of its characters is a `400`, and one at
  /// either end is trimmed with the whitespace there.
  final core.String name;

  /// Identifier of the organization that will own the collection. It must be
  /// the key's organization; omitted, it is that organization.
  final core.String? organization_id;

  /// Reads a `CollectionCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionCreateParams(
      description: wire.fieldOrNull(map, 'description', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.fieldOrNull(map, 'organization_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'description': ?description,
    'is_private': is_private,
    'name': name,
    'organization_id': ?organization_id,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionCreateParams &&
          other.description == description &&
          other.is_private == is_private &&
          other.name == name &&
          other.organization_id == organization_id);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([description, is_private, name, organization_id]);
}
