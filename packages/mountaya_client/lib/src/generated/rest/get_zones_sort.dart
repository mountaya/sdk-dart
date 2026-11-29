// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// A set of values the contract writes inline, which it names `GetZonesSort`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const GetZonesSort(core.String value) implements core.String {
  /// `-updated_at`, as the wire spells it.
  static const GetZonesSort updatedAtDescending = GetZonesSort('-updated_at');

  /// `updated_at`, as the wire spells it.
  static const GetZonesSort updatedAt = GetZonesSort('updated_at');

  /// `-created_at`, as the wire spells it.
  static const GetZonesSort createdAtDescending = GetZonesSort('-created_at');

  /// `created_at`, as the wire spells it.
  static const GetZonesSort createdAt = GetZonesSort('created_at');

  /// `name`, as the wire spells it.
  static const GetZonesSort name = GetZonesSort('name');

  /// `-name`, as the wire spells it.
  static const GetZonesSort nameDescending = GetZonesSort('-name');

  /// Reads a `GetZonesSort` from its wire value, which may be one this build
  /// has never seen.
  static GetZonesSort fromJson(core.Object? json) =>
      GetZonesSort(wire.string(json));
}
