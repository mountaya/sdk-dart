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

/// The recurring interval a price bills on. It reads beside a catalog price's
/// amount. Only recurring intervals appear: the catalog holds no one-time
/// prices, and the one price it sells, the Data API's, recurs every month.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const BillingInterval(core.String value) implements core.String {
  /// The price recurs every month.
  static const BillingInterval month = BillingInterval('month');

  /// The price recurs every year. The catalog sells no such price.
  static const BillingInterval year = BillingInterval('year');

  /// Reads a `BillingInterval` from its wire value, which may be one this build
  /// has never seen.
  static BillingInterval fromJson(core.Object? json) =>
      BillingInterval(wire.string(json));
}
