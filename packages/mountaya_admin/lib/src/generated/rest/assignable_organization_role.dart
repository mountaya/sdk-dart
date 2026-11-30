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

/// A role that can be granted to a member, by invitation or by changing an
/// existing member's role. It is `OrganizationRole` without `owner`: an
/// organization has exactly one owner, and that role is never granted through
/// either operation.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AssignableOrganizationRole(core.String value)
    implements core.String {
  /// Manages content, members and their roles, and the organization's keys,
  /// settings, billing and AI configuration.
  static const AssignableOrganizationRole admin = AssignableOrganizationRole(
    'admin',
  );

  /// Can add and edit content.
  static const AssignableOrganizationRole contributor =
      AssignableOrganizationRole('contributor');

  /// Read-only access.
  static const AssignableOrganizationRole viewer = AssignableOrganizationRole(
    'viewer',
  );

  /// Reads an `AssignableOrganizationRole` from its wire value, which may be
  /// one this build has never seen.
  static AssignableOrganizationRole fromJson(core.Object? json) =>
      AssignableOrganizationRole(wire.string(json));
}
