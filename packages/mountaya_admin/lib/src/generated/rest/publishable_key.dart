// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'publishable_key_scope.dart';

/// A publishable key: the credential a browser presents. It is safe to ship in
/// a page, which is why what it reaches is narrowed by its scopes and why a
/// `management` scope is never enough on its own.
final class PublishableKey {
  /// Creates a `PublishableKey` from the properties it is given.
  const PublishableKey({
    required this.created_at,
    required this.etag,
    required this.id,
    required this.key,
    this.last_used_at,
    required this.name,
    required this.organization_id,
    this.revoked_at,
    required this.scopes,
  });

  /// Timestamp of the publishable key's creation.
  final core.DateTime created_at;

  /// The version of the key, the one the `ETag` of a read of it carries, opaque
  /// and compared whole. It moves on every change to the key's name or scopes
  /// and when it is revoked. Send it as `If-Match` to make
  /// `patchOrganizationPublishableKey` or `deleteOrganizationPublishableKey`
  /// conditional.
  final core.String etag;

  /// Identifier of the key. It is what names the key on an update or a
  /// revocation, and is not the key itself.
  final core.String id;

  /// The key value, the `pk_` token a client sends as `X-API-Key`. Always the
  /// `pk_` prefix followed by 32 lowercase hexadecimal characters, 35 in all,
  /// the shape every key is minted with. It is returned in full on every read,
  /// because a publishable key is meant to be seen.
  final core.String key;

  /// Timestamp of the last request that presented this key, recorded at most
  /// once a minute, so it may trail the latest use by up to a minute. Absent on
  /// a key never used.
  final core.DateTime? last_used_at;

  /// Display name of the publishable key.
  final core.String name;

  /// Identifier of the organization the key belongs to.
  final core.String organization_id;

  /// Timestamp of the key's revocation. Absent on a key still in force.
  final core.DateTime? revoked_at;

  /// The scopes the key carries, each at most once, in the order
  /// `PublishableKeyScope` declares them whatever order they were sent in. A
  /// key in force carries at least one, and one carrying `management` carries
  /// no other. A revoked key lists what it carried when it was revoked, which
  /// can be none. The list is what the key was given and nothing more, so no
  /// scope appears because another is present. A scope stays listed when its
  /// product is later switched off for the organization, and answers `402`
  /// where it is used until the product returns.
  final core.List<PublishableKeyScope> scopes;

  /// Reads a `PublishableKey` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static PublishableKey fromJson(core.Object? json) {
    final map = wire.object(json);
    return PublishableKey(
      created_at: wire.field(map, 'created_at', wire.dateTime),
      etag: wire.field(map, 'etag', wire.string),
      id: wire.field(map, 'id', wire.string),
      key: wire.field(map, 'key', wire.string),
      last_used_at: wire.fieldOrNull(map, 'last_used_at', wire.dateTime),
      name: wire.field(map, 'name', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      revoked_at: wire.fieldOrNull(map, 'revoked_at', wire.dateTime),
      scopes: wire.field(
        map,
        'scopes',
        wire.listOf(PublishableKeyScope.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'created_at': wire.writeDateTime(created_at),
    'etag': etag,
    'id': id,
    'key': key,
    'last_used_at': ?wire.orNull(last_used_at, wire.writeDateTime),
    'name': name,
    'organization_id': organization_id,
    'revoked_at': ?wire.orNull(revoked_at, wire.writeDateTime),
    'scopes': scopes,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PublishableKey &&
          other.created_at == created_at &&
          other.etag == etag &&
          other.id == id &&
          other.key == key &&
          other.last_used_at == last_used_at &&
          other.name == name &&
          other.organization_id == organization_id &&
          other.revoked_at == revoked_at &&
          wire.same(other.scopes, scopes));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    created_at,
    etag,
    id,
    key,
    last_used_at,
    name,
    organization_id,
    revoked_at,
    wire.hashOf(scopes),
  ]);
}
