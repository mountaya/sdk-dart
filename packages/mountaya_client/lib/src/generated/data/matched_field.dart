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

/// Field on a searchable entity that matched a search query. Used by full-text
/// search to indicate which property produced the match.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const MatchedField(core.String value) implements core.String {
  /// The entity's name field matched the query.
  static const MatchedField name = MatchedField('NAME');

  /// The entity's description field matched the query.
  static const MatchedField description = MatchedField('DESCRIPTION');

  /// Reads a `MatchedField` from its wire value, which may be one this build
  /// has never seen.
  static MatchedField fromJson(core.Object? json) =>
      MatchedField(wire.string(json));
}
