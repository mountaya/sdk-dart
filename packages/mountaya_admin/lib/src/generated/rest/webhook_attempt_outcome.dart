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

/// How one attempt of a delivery ended.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WebhookAttemptOutcome(core.String value)
    implements core.String {
  /// The endpoint answered a `2xx` within 10 seconds, or the email was sent.
  static const WebhookAttemptOutcome succeeded = WebhookAttemptOutcome(
    'succeeded',
  );

  /// The attempt failed. `failure_kind` says how and `failure_class` whose the
  /// failure is.
  static const WebhookAttemptOutcome failed = WebhookAttemptOutcome('failed');

  /// The attempt was not made: its endpoint was disabled or deleted first, no
  /// delivery slot came free before its schedule ended, or the recipient of a
  /// notification email stopped receiving it before it was sent.
  static const WebhookAttemptOutcome canceled = WebhookAttemptOutcome(
    'canceled',
  );

  /// Reads a `WebhookAttemptOutcome` from its wire value, which may be one this
  /// build has never seen.
  static WebhookAttemptOutcome fromJson(core.Object? json) =>
      WebhookAttemptOutcome(wire.string(json));
}
