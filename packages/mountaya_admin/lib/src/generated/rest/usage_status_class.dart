// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The status class a request was counted under, and the dimension availability
/// is read from. It is derived from the terminal error a request produced
/// rather than from its status line: a Data API query whose field fails is
/// transported as `200` with an `errors` array, and it is classified here from
/// that entry's `extensions.code`, so a failure upstream of the answer reads
/// `5xx` on both surfaces. Availability is `2xx / (2xx + 5xx)`; `4xx` is
/// excluded, because a malformed request is not an outage. A request whose
/// caller went away before its answer began is counted under no class, however
/// long it had waited: a request too slow is the server's to fail, at its own
/// time budget, as the `504` counted `5xx`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageStatusClass(core.String value)
    implements core.String {
  /// The request succeeded. It is what a monthly allowance counts on the
  /// counted surfaces (`api` and `mcp` on the Data API, `api` and `embedding`
  /// on the Tile API), and on the Data API what a self-serve organization is
  /// invoiced for.
  static const UsageStatusClass class2xx = UsageStatusClass('2xx');

  /// The request was refused for a reason the caller owns: invalid input, a key
  /// outside its scope, an exhausted allowance, or a missing payment method.
  /// Not counted against availability.
  static const UsageStatusClass class4xx = UsageStatusClass('4xx');

  /// The request failed inside Mountaya or inside something Mountaya depends
  /// on. Counted against availability.
  static const UsageStatusClass class5xx = UsageStatusClass('5xx');

  /// Reads a `UsageStatusClass` from its wire value, which may be one this
  /// build has never seen.
  static UsageStatusClass fromJson(core.Object? json) =>
      UsageStatusClass(wire.string(json));
}
