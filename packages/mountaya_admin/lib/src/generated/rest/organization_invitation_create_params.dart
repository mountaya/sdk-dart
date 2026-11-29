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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'assignable_organization_role.dart';

/// One invitation: the address invited and the role it grants on acceptance.
/// One request invites one address; a client inviting several sends one request
/// for each.
final class OrganizationInvitationCreateParams {
  /// Creates an `OrganizationInvitationCreateParams` from the properties it is
  /// given.
  const OrganizationInvitationCreateParams({
    required this.email,
    required this.role,
  });

  /// The address to invite, any well-formed address, stored trimmed and
  /// lowercased. It need not belong to an account: the invitation waits for the
  /// person to sign up and verify it. Nothing is sent to it by this operation.
  /// Whether an account carries it never changes the answer.
  final core.String email;

  /// The role the person holds once they accept. `owner` is not among the
  /// values: it is never granted by invitation. Only the owner invites as
  /// `admin`, signed in to Mountaya's web application: under a key, `admin` is
  /// a `403` whoever asks.
  final AssignableOrganizationRole role;

  /// Reads an `OrganizationInvitationCreateParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationInvitationCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationInvitationCreateParams(
      email: wire.field(map, 'email', wire.string),
      role: wire.field(map, 'role', AssignableOrganizationRole.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'email': email,
    'role': role,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationInvitationCreateParams &&
          other.email == email &&
          other.role == role);

  @core.override
  core.int get hashCode => core.Object.hashAll([email, role]);
}
