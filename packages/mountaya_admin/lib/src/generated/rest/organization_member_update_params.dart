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

/// A change to one member's role. The role is the whole of what a membership
/// carries that a caller can change. `owner` cannot be granted here and the
/// owner's own role cannot be changed: ownership moves only in Mountaya's web
/// application. Only the owner grants `admin` or takes it away, and only there:
/// under a key, granting `admin` or changing the role of a member who holds it
/// is a `403`, the owner's own session included.
final class OrganizationMemberUpdateParams {
  /// Creates an `OrganizationMemberUpdateParams` from the properties it is
  /// given.
  const OrganizationMemberUpdateParams({required this.role});

  /// The role the member holds after the change. `owner` is not among the
  /// values: it is never granted here.
  final AssignableOrganizationRole role;

  /// Reads an `OrganizationMemberUpdateParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationMemberUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationMemberUpdateParams(
      role: wire.field(map, 'role', AssignableOrganizationRole.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'role': role};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationMemberUpdateParams && other.role == role);

  @core.override
  core.int get hashCode => core.Object.hashAll([role]);
}
