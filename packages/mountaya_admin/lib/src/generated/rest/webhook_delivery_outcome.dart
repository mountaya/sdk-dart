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

/// Where a delivery stands.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookDeliveryOutcome(core.String value)
    implements core.String {
  /// Not attempted yet, or a notification email handed over whose status is not
  /// known yet.
  static const WebhookDeliveryOutcome pending = WebhookDeliveryOutcome(
    'pending',
  );

  /// Attempted and failed, with another attempt scheduled.
  static const WebhookDeliveryOutcome retrying = WebhookDeliveryOutcome(
    'retrying',
  );

  /// Delivered: the endpoint answered a `2xx`, or the email was sent.
  static const WebhookDeliveryOutcome succeeded = WebhookDeliveryOutcome(
    'succeeded',
  );

  /// Every attempt the schedule allows failed, and none is left.
  static const WebhookDeliveryOutcome exhausted = WebhookDeliveryOutcome(
    'exhausted',
  );

  /// Stopped before it succeeded: its endpoint was disabled or deleted, no
  /// delivery slot came free before its schedule ended, or the recipient of a
  /// notification email stopped receiving it before it was sent.
  static const WebhookDeliveryOutcome canceled = WebhookDeliveryOutcome(
    'canceled',
  );

  /// Reads a `WebhookDeliveryOutcome` from its wire value, which may be one
  /// this build has never seen.
  static WebhookDeliveryOutcome fromJson(core.Object? json) =>
      WebhookDeliveryOutcome(wire.string(json));
}
