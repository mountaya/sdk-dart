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

/// An object the contract writes inline, which it names
/// `ResponseMetadataPostOrganizationInvitationMember`.
final class ResponseMetadataPostOrganizationInvitationMember {
  /// Creates a `ResponseMetadataPostOrganizationInvitationMember` from the
  /// properties it is given.
  const ResponseMetadataPostOrganizationInvitationMember({
    required this.user_id,
  });

  /// Identifier of the member, as a member listing carries it.
  final core.String user_id;

  /// Reads a `ResponseMetadataPostOrganizationInvitationMember` from the JSON
  /// object the contract describes, ignoring every key it does not declare.
  static ResponseMetadataPostOrganizationInvitationMember fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return ResponseMetadataPostOrganizationInvitationMember(
      user_id: wire.field(map, 'user_id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'user_id': user_id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPostOrganizationInvitationMember &&
          other.user_id == user_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([user_id]);
}
