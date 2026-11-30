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

import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A collection as a webhook event carries it: its identifiers, its name and
/// description, whether it is private, and its version. `getCollection` reads
/// the itineraries and zones it holds.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class CollectionEventObject implements WebhookEventObject {
  /// Creates a `CollectionEventObject` from the properties it is given.
  const CollectionEventObject({
    required this.id,
    required this.organization_id,
    required this.name,
    required this.description,
    required this.is_private,
    required this.version,
    required this.created_by,
    required this.created_at,
    required this.updated_at,
  });

  /// The kind of object this is, always `collection`: the family of the event
  /// types that carry it, and what tells the members of `WebhookEventObject`
  /// apart.
  ///
  /// It is always `collection`, the value naming this member of its union,
  /// which the type writes itself.
  core.String get object => 'collection';

  /// Identifier of the collection.
  final core.String id;

  /// Identifier of the organization the collection belongs to.
  final core.String organization_id;

  /// The collection's name.
  final core.String name;

  /// The collection's description, null when it has none.
  final core.String? description;

  /// Whether the collection is private to the organization.
  final core.bool is_private;

  /// The collection's version once this change was made. It climbs with every
  /// change a read of the collection shows, so of two events about one
  /// collection the one carrying the higher `version` is the later state:
  /// events are not delivered in order. A delete is the collection's last
  /// version change: `collection.deleted` carries the version one past the last
  /// the collection held, so an event about it that arrives after its delete is
  /// never the later state.
  final core.int version;

  /// The user who created the collection.
  final RelationToUser created_by;

  /// When the collection was created.
  final core.DateTime created_at;

  /// When the collection last changed.
  final core.DateTime updated_at;

  /// Reads a `CollectionEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static CollectionEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return CollectionEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      description: wire.fieldOrNull(map, 'description', wire.string),
      is_private: wire.field(map, 'is_private', wire.boolean),
      version: wire.field(map, 'version', wire.integer),
      created_by: wire.field(map, 'created_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'name': name,
    'description': description,
    'is_private': is_private,
    'version': version,
    'created_by': created_by.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is CollectionEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.name == name &&
          other.description == description &&
          other.is_private == is_private &&
          other.version == version &&
          other.created_by == created_by &&
          other.created_at == created_at &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    name,
    description,
    is_private,
    version,
    created_by,
    created_at,
    updated_at,
  ]);
}
