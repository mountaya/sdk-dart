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

/// The window a webhook reliability report covers, ending at the hour the
/// report is asked in.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookHealthWindow(core.String value)
    implements core.String {
  /// The last 24 hours, an hour at a time.
  static const WebhookHealthWindow window24h = WebhookHealthWindow('24h');

  /// The last 7 days, an hour at a time.
  static const WebhookHealthWindow window7d = WebhookHealthWindow('7d');

  /// The last 30 days, a day at a time.
  static const WebhookHealthWindow window30d = WebhookHealthWindow('30d');

  /// Reads a `WebhookHealthWindow` from its wire value, which may be one this
  /// build has never seen.
  static WebhookHealthWindow fromJson(core.Object? json) =>
      WebhookHealthWindow(wire.string(json));
}
