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

import 'package:mountaya_client/src/generated/rest/organization_role.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// Somebody who has joined an organization, with the role they hold in it. An
/// invitation that has not been accepted is not a member: it is an
/// `OrganizationInvitation`, listed by `getOrganizationInvitations`.
final class OrganizationMember {
  /// Creates an `OrganizationMember` from the properties it is given.
  const OrganizationMember({
    required this.user_id,
    this.email,
    this.name,
    required this.role,
    required this.joined_at,
  });

  /// Identifier of the member's account. It is what names them on
  /// `patchOrganizationMember` and `deleteOrganizationMember`, and the
  /// `user_id` a session token is minted for when a page acts as them.
  final core.String user_id;

  /// The member's account address. Absent for a member whose account cannot be
  /// resolved at that moment, who is listed without it.
  final core.String? email;

  /// The member's display name, present when the member has set one and their
  /// account can be resolved. Unbounded, unlike the name of a resource this API
  /// mints: it belongs to the person's account, and no operation here writes
  /// it.
  final core.String? name;

  /// What the member may do in this organization.
  final OrganizationRole role;

  /// When the member joined: when the invitation was accepted, or when the
  /// organization was created for its owner.
  final core.DateTime joined_at;

  /// Reads an `OrganizationMember` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static OrganizationMember fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationMember(
      user_id: wire.field(map, 'user_id', wire.string),
      email: wire.fieldOrNull(map, 'email', wire.string),
      name: wire.fieldOrNull(map, 'name', wire.string),
      role: wire.field(map, 'role', OrganizationRole.fromJson),
      joined_at: wire.field(map, 'joined_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'user_id': user_id,
    'email': ?email,
    'name': ?name,
    'role': role,
    'joined_at': wire.writeDateTime(joined_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationMember &&
          other.user_id == user_id &&
          other.email == email &&
          other.name == name &&
          other.role == role &&
          other.joined_at == joined_at);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([user_id, email, name, role, joined_at]);
}
