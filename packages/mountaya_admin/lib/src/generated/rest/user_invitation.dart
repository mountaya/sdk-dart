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

import 'assignable_organization_role.dart';
import 'capability.dart';

/// An invitation as the invited person reads it under `/v1/me/invitations`:
/// which organization it is to, what that organization holds, and the role it
/// grants. It is matched to the person by an address their account has
/// verified, so an invitation to an address the account has not verified is not
/// listed.
final class UserInvitation {
  /// Creates a `UserInvitation` from the properties it is given.
  const UserInvitation({
    required this.id,
    required this.organization_id,
    required this.organization_name,
    required this.organization_capabilities,
    required this.role,
    required this.created_at,
    required this.expires_at,
  });

  /// Identifier of the invitation, which `postMyInvitationAccept` and
  /// `deleteMyInvitation` take.
  final core.String id;

  /// Identifier of the organization the invitation is to.
  final core.String organization_id;

  /// The organization's display name, as it appears to its members.
  final core.String organization_name;

  /// The products the organization holds, as `Capability` members, each at most
  /// once and sorted alphabetically, so a person sees what an organization
  /// offers before answering. Empty when it holds none.
  final core.List<Capability> organization_capabilities;

  /// The role accepting grants.
  final AssignableOrganizationRole role;

  /// When the invitation was made.
  final core.DateTime created_at;

  /// When the invitation lapses unanswered, thirty days after it was made.
  final core.DateTime expires_at;

  /// Reads a `UserInvitation` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static UserInvitation fromJson(core.Object? json) {
    final map = wire.object(json);
    return UserInvitation(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      organization_name: wire.field(map, 'organization_name', wire.string),
      organization_capabilities: wire.field(
        map,
        'organization_capabilities',
        wire.listOf(Capability.fromJson),
      ),
      role: wire.field(map, 'role', AssignableOrganizationRole.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      expires_at: wire.field(map, 'expires_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'organization_id': organization_id,
    'organization_name': organization_name,
    'organization_capabilities': organization_capabilities,
    'role': role,
    'created_at': wire.writeDateTime(created_at),
    'expires_at': wire.writeDateTime(expires_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is UserInvitation &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.organization_name == organization_name &&
          wire.same(
            other.organization_capabilities,
            organization_capabilities,
          ) &&
          other.role == role &&
          other.created_at == created_at &&
          other.expires_at == expires_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    organization_name,
    wire.hashOf(organization_capabilities),
    role,
    created_at,
    expires_at,
  ]);
}
