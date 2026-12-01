// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// An organization as a webhook event carries it: its identifier, its name and
/// its version. `getOrganization` reads the rest.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationEventObject implements WebhookEventObject {
  /// Creates an `OrganizationEventObject` from the properties it is given.
  const OrganizationEventObject({
    required this.id,
    required this.name,
    required this.version,
    required this.created_at,
    required this.updated_at,
  });

  /// The kind of object this is, always `organization`: the family of the event
  /// types that carry it, and what tells the members of `WebhookEventObject`
  /// apart.
  ///
  /// It is always `organization`, the value naming this member of its union,
  /// which the type writes itself.
  core.String get object => 'organization';

  /// Identifier of the organization.
  final core.String id;

  /// The organization's name.
  final core.String name;

  /// The organization's version once this change was made. It climbs with every
  /// change a read of the organization shows, so of two events about one
  /// organization the one carrying the higher `version` is the later state:
  /// events are not delivered in order.
  final core.int version;

  /// When the organization was created.
  final core.DateTime created_at;

  /// When the organization's own fields last changed.
  final core.DateTime updated_at;

  /// Reads an `OrganizationEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationEventObject(
      id: wire.field(map, 'id', wire.string),
      name: wire.field(map, 'name', wire.string),
      version: wire.field(map, 'version', wire.integer),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'name': name,
    'version': version,
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationEventObject &&
          other.id == id &&
          other.name == name &&
          other.version == version &&
          other.created_at == created_at &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([id, name, version, created_at, updated_at]);
}
