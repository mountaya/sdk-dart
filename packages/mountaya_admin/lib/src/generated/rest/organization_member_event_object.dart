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

import 'organization_member_deletion_reason.dart';
import 'webhook_event_object.dart';

/// A membership as a webhook event carries it: the member's account and the
/// role they hold. The member's address and name are not carried:
/// `getOrganizationMembers` lists them while they are a member.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class OrganizationMemberEventObject implements WebhookEventObject {
  /// Creates an `OrganizationMemberEventObject` from the properties it is
  /// given.
  const OrganizationMemberEventObject({
    required this.user_id,
    required this.role,
    required this.joined_at,
    this.reason,
  });

  /// The kind of object this is, always `organization.member`: the family of
  /// the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.member`, the value naming this member of its
  /// union, which the type writes itself.
  core.String get object => 'organization.member';

  /// Identifier of the member's account, the `user_id` that names them on
  /// `patchOrganizationMember` and `deleteOrganizationMember`.
  final core.String user_id;

  /// The role the member holds once this change was made, or held when they
  /// left.
  final OrganizationRole role;

  /// When the member joined the organization.
  final core.DateTime joined_at;

  /// Why the membership ended. Present on `organization.member.deleted` alone.
  final OrganizationMemberDeletionReason? reason;

  /// Reads an `OrganizationMemberEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationMemberEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationMemberEventObject(
      user_id: wire.field(map, 'user_id', wire.string),
      role: wire.field(map, 'role', OrganizationRole.fromJson),
      joined_at: wire.field(map, 'joined_at', wire.dateTime),
      reason: wire.fieldOrNull(
        map,
        'reason',
        OrganizationMemberDeletionReason.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'user_id': user_id,
    'role': role,
    'joined_at': wire.writeDateTime(joined_at),
    'reason': ?reason,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationMemberEventObject &&
          other.user_id == user_id &&
          other.role == role &&
          other.joined_at == joined_at &&
          other.reason == reason);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([user_id, role, joined_at, reason]);
}
