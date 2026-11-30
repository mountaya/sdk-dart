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

/// How a subscription is paid for. It is what tells a reader whether adding a
/// card changes anything: a subscription collected by invoice is settled
/// outside the card on file, and one charged automatically is not. The Data API
/// subscription, the one an operation in this contract opens, is charged
/// automatically; one collected by invoice is one Mountaya arranged separately.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SubscriptionCollectionMethod(core.String value)
    implements core.String {
  /// Charged automatically to the card on file.
  static const SubscriptionCollectionMethod chargeAutomatically =
      SubscriptionCollectionMethod('charge-automatically');

  /// Billed by invoice and settled separately.
  static const SubscriptionCollectionMethod sendInvoice =
      SubscriptionCollectionMethod('send-invoice');

  /// Reads a `SubscriptionCollectionMethod` from its wire value, which may be
  /// one this build has never seen.
  static SubscriptionCollectionMethod fromJson(core.Object? json) =>
      SubscriptionCollectionMethod(wire.string(json));
}
