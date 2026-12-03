// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// Why a subscription ended, so a client can tell the payer what happened and
/// what, if anything, is left to settle.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SubscriptionEndReason(core.String value)
    implements core.String {
  /// Its end was asked for, by its owner, by the organization's agreement with
  /// Mountaya taking over its billing, or by Mountaya.
  static const SubscriptionEndReason requested = SubscriptionEndReason(
    'requested',
  );

  /// Its payments still failed after every retry, so Mountaya ended it with a
  /// final invoice for the requests made since the last invoice.
  static const SubscriptionEndReason paymentFailed = SubscriptionEndReason(
    'payment-failed',
  );

  /// A payment of it was disputed with the payer's bank.
  static const SubscriptionEndReason paymentDisputed = SubscriptionEndReason(
    'payment-disputed',
  );

  /// Reads a `SubscriptionEndReason` from its wire value, which may be one this
  /// build has never seen.
  static SubscriptionEndReason fromJson(core.Object? json) =>
      SubscriptionEndReason(wire.string(json));
}
