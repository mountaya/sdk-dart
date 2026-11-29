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

/// An object the contract writes inline, which it names
/// `ResponseMetadataPostOrganizationInvitationInvitation`.
final class ResponseMetadataPostOrganizationInvitationInvitation {
  /// Creates a `ResponseMetadataPostOrganizationInvitationInvitation` from the
  /// properties it is given.
  const ResponseMetadataPostOrganizationInvitationInvitation({
    required this.id,
  });

  /// Identifier of the invitation, which `getOrganizationInvitation` reads and
  /// `deleteOrganizationInvitation` withdraws.
  final core.String id;

  /// Reads a `ResponseMetadataPostOrganizationInvitationInvitation` from the
  /// JSON object the contract describes, ignoring every key it does not
  /// declare.
  static ResponseMetadataPostOrganizationInvitationInvitation fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return ResponseMetadataPostOrganizationInvitationInvitation(
      id: wire.field(map, 'id', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'id': id};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataPostOrganizationInvitationInvitation &&
          other.id == id);

  @core.override
  core.int get hashCode => core.Object.hashAll([id]);
}
