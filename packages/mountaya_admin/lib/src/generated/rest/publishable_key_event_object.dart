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

import 'publishable_key_scope.dart';
import 'webhook_event_object.dart';

/// A publishable key as a webhook event carries it: its identifiers, its name,
/// its scopes and the last four characters of its value. The value itself is
/// never carried: `getOrganizationPublishableKey` reads it.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class PublishableKeyEventObject implements WebhookEventObject {
  /// Creates a `PublishableKeyEventObject` from the properties it is given.
  const PublishableKeyEventObject({
    required this.id,
    required this.organization_id,
    required this.name,
    required this.scopes,
    required this.suffix,
    required this.version,
    required this.created_at,
    this.revoked_at,
  });

  /// The kind of object this is, always `organization.publishable_key`: the
  /// family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.publishable_key`, the value naming this member
  /// of its union, which the type writes itself.
  core.String get object => 'organization.publishable_key';

  /// Identifier of the key.
  final core.String id;

  /// Identifier of the organization the key belongs to.
  final core.String organization_id;

  /// The key's name.
  final core.String name;

  /// The scopes the key carries once this change was made.
  final core.List<PublishableKeyScope> scopes;

  /// The last four characters of the key's value.
  final core.String suffix;

  /// The key's version once this change was made. It climbs with every change a
  /// read of the key shows, so of two events about one key the one carrying the
  /// higher `version` is the later state: events are not delivered in order.
  final core.int version;

  /// When the key was created.
  final core.DateTime created_at;

  /// When the key was revoked. Present once it is.
  final core.DateTime? revoked_at;

  /// Reads a `PublishableKeyEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PublishableKeyEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return PublishableKeyEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      name: wire.field(map, 'name', wire.string),
      scopes: wire.field(
        map,
        'scopes',
        wire.listOf(PublishableKeyScope.fromJson),
      ),
      suffix: wire.field(map, 'suffix', wire.string),
      version: wire.field(map, 'version', wire.integer),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      revoked_at: wire.fieldOrNull(map, 'revoked_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'name': name,
    'scopes': scopes,
    'suffix': suffix,
    'version': version,
    'created_at': wire.writeDateTime(created_at),
    'revoked_at': ?wire.orNull(revoked_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PublishableKeyEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.name == name &&
          wire.same(other.scopes, scopes) &&
          other.suffix == suffix &&
          other.version == version &&
          other.created_at == created_at &&
          other.revoked_at == revoked_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    name,
    wire.hashOf(scopes),
    suffix,
    version,
    created_at,
    revoked_at,
  ]);
}
