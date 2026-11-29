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

/// A set of values the contract writes inline, which it names
/// `GetOrganizationPublishableKeysSort`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const GetOrganizationPublishableKeysSort(core.String value)
    implements core.String {
  /// `-created_at`, as the wire spells it.
  static const GetOrganizationPublishableKeysSort createdAtDescending =
      GetOrganizationPublishableKeysSort('-created_at');

  /// `created_at`, as the wire spells it.
  static const GetOrganizationPublishableKeysSort createdAt =
      GetOrganizationPublishableKeysSort('created_at');

  /// `name`, as the wire spells it.
  static const GetOrganizationPublishableKeysSort name =
      GetOrganizationPublishableKeysSort('name');

  /// `-name`, as the wire spells it.
  static const GetOrganizationPublishableKeysSort nameDescending =
      GetOrganizationPublishableKeysSort('-name');

  /// Reads a `GetOrganizationPublishableKeysSort` from its wire value, which
  /// may be one this build has never seen.
  static GetOrganizationPublishableKeysSort fromJson(core.Object? json) =>
      GetOrganizationPublishableKeysSort(wire.string(json));
}
