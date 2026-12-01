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

import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'assignable_organization_role.dart';
import 'webhook_event_object.dart';

/// An invitation as a webhook event carries it: the address it names, the role
/// it grants, who made it and when it lapses. It is the invitation as it stood
/// when the change was made, so the one an `organization.invitation.accepted`
/// carries is consumed by then.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationInvitationEventObject implements WebhookEventObject {
  /// Creates an `OrganizationInvitationEventObject` from the properties it is
  /// given.
  const OrganizationInvitationEventObject({
    required this.id,
    required this.email,
    required this.role,
    required this.invited_by,
    required this.created_at,
    required this.expires_at,
  });

  /// The kind of object this is, always `organization.invitation`: the family
  /// of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.invitation`, the value naming this member of
  /// its union, which the type writes itself.
  core.String get object => 'organization.invitation';

  /// Identifier of the invitation.
  final core.String id;

  /// The address invited, trimmed and lowercased.
  final core.String email;

  /// The role the person holds once they accept.
  final AssignableOrganizationRole role;

  /// The member who made the invitation.
  final RelationToUser invited_by;

  /// When the invitation was made.
  final core.DateTime created_at;

  /// When the invitation lapses unanswered, thirty days after it was made.
  final core.DateTime expires_at;

  /// Reads an `OrganizationInvitationEventObject` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationInvitationEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationInvitationEventObject(
      id: wire.field(map, 'id', wire.string),
      email: wire.field(map, 'email', wire.string),
      role: wire.field(map, 'role', AssignableOrganizationRole.fromJson),
      invited_by: wire.field(map, 'invited_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      expires_at: wire.field(map, 'expires_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'email': email,
    'role': role,
    'invited_by': invited_by.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'expires_at': wire.writeDateTime(expires_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationInvitationEventObject &&
          other.id == id &&
          other.email == email &&
          other.role == role &&
          other.invited_by == invited_by &&
          other.created_at == created_at &&
          other.expires_at == expires_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    email,
    role,
    invited_by,
    created_at,
    expires_at,
  ]);
}
