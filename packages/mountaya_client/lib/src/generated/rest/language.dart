// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Supported language for user-facing content.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const Language(core.String value) implements core.String {
  /// English.
  static const Language en = Language('en');

  /// French.
  static const Language fr = Language('fr');

  /// Spanish.
  static const Language es = Language('es');

  /// Italian.
  static const Language it = Language('it');

  /// German.
  static const Language de = Language('de');

  /// Chinese (Simplified).
  static const Language zh = Language('zh');

  /// Japanese.
  static const Language ja = Language('ja');

  /// Reads a `Language` from its wire value, which may be one this build has
  /// never seen.
  static Language fromJson(core.Object? json) => Language(wire.string(json));
}
