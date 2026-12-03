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

import 'webhook_delivery_trigger_kind.dart';
import 'webhook_event_type.dart';

/// A resend, a test or a redelivery `postOrganizationWebhookDelivery` started.
/// The deliveries it starts run after the answer, and each carries its `id` as
/// `trigger_id`, which `getOrganizationWebhookDeliveries` filters on.
final class WebhookDeliveryTrigger {
  /// Creates a `WebhookDeliveryTrigger` from the properties it is given.
  const WebhookDeliveryTrigger({
    required this.id,
    required this.kind,
    required this.webhook_endpoint_id,
    this.event_id,
    this.event_type,
    this.since,
    required this.delivery_id,
    required this.created_at,
  });

  /// Identifier of the resend, test or redelivery.
  final core.String id;

  /// Which of the three it is.
  final WebhookDeliveryTriggerKind kind;

  /// Identifier of the endpoint it delivers to.
  final core.String webhook_endpoint_id;

  /// The event resent, on a resend.
  final core.String? event_id;

  /// The type of the test event, on a test.
  final WebhookEventType? event_type;

  /// The instant the redelivery starts from, on a redelivery.
  final core.DateTime? since;

  /// The delivery a resend or a test started, which
  /// `getOrganizationWebhookDelivery` reads. Null on a redelivery, which starts
  /// one delivery per event as it goes.
  final core.String? delivery_id;

  /// When it was asked for.
  final core.DateTime created_at;

  /// Reads a `WebhookDeliveryTrigger` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryTrigger fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryTrigger(
      id: wire.field(map, 'id', wire.string),
      kind: wire.field(map, 'kind', WebhookDeliveryTriggerKind.fromJson),
      webhook_endpoint_id: wire.field(map, 'webhook_endpoint_id', wire.string),
      event_id: wire.fieldOrNull(map, 'event_id', wire.string),
      event_type: wire.fieldOrNull(
        map,
        'event_type',
        WebhookEventType.fromJson,
      ),
      since: wire.fieldOrNull(map, 'since', wire.dateTime),
      delivery_id: wire.fieldOrNull(map, 'delivery_id', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'kind': kind,
    'webhook_endpoint_id': webhook_endpoint_id,
    'event_id': ?event_id,
    'event_type': ?event_type,
    'since': ?wire.orNull(since, wire.writeDateTime),
    'delivery_id': delivery_id,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryTrigger &&
          other.id == id &&
          other.kind == kind &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.event_id == event_id &&
          other.event_type == event_type &&
          other.since == since &&
          other.delivery_id == delivery_id &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    kind,
    webhook_endpoint_id,
    event_id,
    event_type,
    since,
    delivery_id,
    created_at,
  ]);
}
