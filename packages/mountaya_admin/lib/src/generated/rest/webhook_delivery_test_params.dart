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

import 'webhook_event_type.dart';

/// A test event to send an endpoint.
final class WebhookDeliveryTestParams {
  /// Creates a `WebhookDeliveryTestParams` from the properties it is given.
  const WebhookDeliveryTestParams({required this.type});

  /// The type of the test event. Its payload is the example this contract gives
  /// for the type, with an `id` of its own, so a receiver can tell a test by
  /// the identifiers it carries; it is recorded nowhere else, and listed by no
  /// `getOrganizationWebhookEvents`. An endpoint is sent a test of any type,
  /// whether or not its `enabled_events` names it.
  final WebhookEventType type;

  /// Reads a `WebhookDeliveryTestParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryTestParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryTestParams(
      type: wire.field(map, 'type', WebhookEventType.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'type': type};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryTestParams && other.type == type);

  @core.override
  core.int get hashCode => core.Object.hashAll([type]);
}
