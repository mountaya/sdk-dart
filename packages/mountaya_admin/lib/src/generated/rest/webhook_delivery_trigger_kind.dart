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

/// What started a delivery.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookDeliveryTriggerKind(core.String value)
    implements core.String {
  /// The event itself, delivered to a destination it was recorded for.
  static const WebhookDeliveryTriggerKind event = WebhookDeliveryTriggerKind(
    'event',
  );

  /// A resend of one event to one endpoint, asked for with
  /// `postOrganizationWebhookDelivery`.
  static const WebhookDeliveryTriggerKind resend = WebhookDeliveryTriggerKind(
    'resend',
  );

  /// A test event sent to one endpoint, asked for with
  /// `postOrganizationWebhookDelivery`.
  static const WebhookDeliveryTriggerKind test = WebhookDeliveryTriggerKind(
    'test',
  );

  /// A redelivery of every event an endpoint was sent since an instant, asked
  /// for with `postOrganizationWebhookDelivery`.
  static const WebhookDeliveryTriggerKind redelivery =
      WebhookDeliveryTriggerKind('redelivery');

  /// Reads a `WebhookDeliveryTriggerKind` from its wire value, which may be one
  /// this build has never seen.
  static WebhookDeliveryTriggerKind fromJson(core.Object? json) =>
      WebhookDeliveryTriggerKind(wire.string(json));
}
