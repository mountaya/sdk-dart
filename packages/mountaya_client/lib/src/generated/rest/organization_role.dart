// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Role of a user within an organization. Determines permissions in descending
/// order: owner, admin, contributor, viewer.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const OrganizationRole(core.String value)
    implements core.String {
  /// Everything an admin may do and, signed in to Mountaya's web application
  /// only, granting, changing or removing `admin` and transferring ownership.
  /// The organization's one owner cannot be removed, have their role changed or
  /// leave; the role moves only by that transfer.
  static const OrganizationRole owner = OrganizationRole('owner');

  /// Manages content, members and their roles, and the organization's keys,
  /// settings, billing and AI configuration.
  static const OrganizationRole admin = OrganizationRole('admin');

  /// Can add and edit content.
  static const OrganizationRole contributor = OrganizationRole('contributor');

  /// Read-only access.
  static const OrganizationRole viewer = OrganizationRole('viewer');

  /// Reads an `OrganizationRole` from its wire value, which may be one this
  /// build has never seen.
  static OrganizationRole fromJson(core.Object? json) =>
      OrganizationRole(wire.string(json));
}
