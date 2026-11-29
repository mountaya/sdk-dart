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

import 'webhook_delivery_test_params.dart';

/// What to deliver to one of the organization's endpoints, beside
/// `webhook_endpoint_id`: exactly one of `event_id`, a resend of one event;
/// `test`, a test event; or `since`, a redelivery of every event the endpoint
/// was sent from an instant on. None of them, or more than one, is a `400`.
final class WebhookDeliveryCreateParams {
  /// Creates a `WebhookDeliveryCreateParams` from the properties it is given.
  const WebhookDeliveryCreateParams({
    required this.webhook_endpoint_id,
    this.event_id,
    this.test,
    this.since,
  });

  /// Identifier of the endpoint to deliver to. A disabled one is a `409`:
  /// enable it first.
  final core.String webhook_endpoint_id;

  /// A resend: the event to deliver again, recorded in the last 30 days,
  /// whether or not the endpoint was sent it the first time or its
  /// `enabled_events` names its type. It starts one delivery, its own attempts
  /// on the delivery schedule.
  final core.String? event_id;

  /// A test: a test event of the type named, delivered once without retries.
  final WebhookDeliveryTestParams? test;

  /// A redelivery: every event recorded from this instant on, at most 30 days
  /// ago, whose type the endpoint's `enabled_events` names, delivered again
  /// oldest first at a paced rate, each its own delivery carrying the
  /// redelivery's `trigger_id`. An instant further back, or one still to come,
  /// is a `400` naming it.
  final core.DateTime? since;

  /// Reads a `WebhookDeliveryCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryCreateParams(
      webhook_endpoint_id: wire.field(map, 'webhook_endpoint_id', wire.string),
      event_id: wire.fieldOrNull(map, 'event_id', wire.string),
      test: wire.fieldOrNull(map, 'test', WebhookDeliveryTestParams.fromJson),
      since: wire.fieldOrNull(map, 'since', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'webhook_endpoint_id': webhook_endpoint_id,
    'event_id': ?event_id,
    'test': ?test?.toJson(),
    'since': ?wire.orNull(since, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryCreateParams &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.event_id == event_id &&
          other.test == test &&
          other.since == since);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([webhook_endpoint_id, event_id, test, since]);
}
