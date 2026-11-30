// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'response_metadata_post_organization_invitation_invitation.dart';
import 'response_metadata_post_organization_invitation_member.dart';

/// What a refused invitation conflicts with, at `extensions.metadata` of the
/// `409` of `postOrganizationInvitation`. Exactly one of the two is present:
/// `member` when the address already belongs to a member of the organization,
/// and `invitation` when an invitation to it is already waiting for an answer.
final class ResponseMetadataPostOrganizationInvitation {
  /// Creates a `ResponseMetadataPostOrganizationInvitation` from the properties
  /// it is given.
  const ResponseMetadataPostOrganizationInvitation({
    this.member,
    this.invitation,
  });

  /// The member whose account carries the address.
  final ResponseMetadataPostOrganizationInvitationMember? member;

  /// The invitation already waiting for an answer.
  final ResponseMetadataPostOrganizationInvitationInvitation? invitation;

  /// Reads a `ResponseMetadataPostOrganizationInvitation` from the JSON object
  /// the contract describes, ignoring every key it does not declare.
  static ResponseMetadataPostOrganizationInvitation fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return ResponseMetadataPostOrganizationInvitation(
      member: wire.fieldOrNull(
        map,
        'member',
        ResponseMetadataPostOrganizationInvitationMember.fromJson,
      ),
      invitation: wire.fieldOrNull(
        map,
        'invitation',
        ResponseMetadataPostOrganizationInvitationInvitation.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'member': ?member?.toJson(),
    'invitation': ?invitation?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPostOrganizationInvitation &&
          other.member == member &&
          other.invitation == invitation);

  @core.override
  core.int get hashCode => core.Object.hashAll([member, invitation]);
}
