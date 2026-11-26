// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.9.0, model digest
// f9ded6dd4ca71cb8f89c6974c42adec77509ee9a19e5afd01c31b6ea9dcc33ea.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// How a billing product is counted. No kind takes a quantity from a caller:
/// the one product the catalog sells is metered.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const BillingUnitKind(core.String value) implements core.String {
  /// Billed per request, metered and invoiced in arrears at the end of each
  /// billing period, which runs from the day of the month the subscription
  /// opened to the same day of the next month rather than over a calendar
  /// month. The Data API is counted this way.
  static const BillingUnitKind perRequest = BillingUnitKind('per-request');

  /// Reads a `BillingUnitKind` from its wire value, which may be one this build
  /// has never seen.
  static BillingUnitKind fromJson(core.Object? json) =>
      BillingUnitKind(wire.string(json));
}
