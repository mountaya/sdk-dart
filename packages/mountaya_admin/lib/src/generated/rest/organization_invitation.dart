// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'assignable_organization_role.dart';

/// An invitation to join an organization, held by an email address until the
/// person it names accepts or declines it, somebody withdraws it, or it
/// expires. It holds a seat from the moment it is made until then.
///
/// It names the address and never an account: whether an account carries the
/// address is not part of any answer, so an invitation reads the same whether
/// or not the person has signed up. The person finds it, once their account has
/// verified the address, through `getMyInvitations`.
final class OrganizationInvitation {
  /// Creates an `OrganizationInvitation` from the properties it is given.
  const OrganizationInvitation({
    required this.id,
    required this.email,
    required this.role,
    required this.invited_by,
    required this.created_at,
    required this.expires_at,
  });

  /// Identifier of the invitation. It is what `getOrganizationInvitation` and
  /// `deleteOrganizationInvitation` take, and what the invited person accepts
  /// or declines under `/v1/me/invitations`.
  final core.String id;

  /// The address invited, as stored: trimmed and lowercased.
  final core.String email;

  /// The role the person holds once they accept. `owner` is not among the
  /// values: it is never granted by invitation.
  final AssignableOrganizationRole role;

  /// The member who made the invitation.
  final RelationToUser invited_by;

  /// When the invitation was made.
  final core.DateTime created_at;

  /// When the invitation lapses unanswered, thirty days after it was made. An
  /// expired invitation frees its seat and is listed nowhere, and the address
  /// may be invited again.
  final core.DateTime expires_at;

  /// Reads an `OrganizationInvitation` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationInvitation fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationInvitation(
      id: wire.field(map, 'id', wire.string),
      email: wire.field(map, 'email', wire.string),
      role: wire.field(map, 'role', AssignableOrganizationRole.fromJson),
      invited_by: wire.field(map, 'invited_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      expires_at: wire.field(map, 'expires_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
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
      (other is OrganizationInvitation &&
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
