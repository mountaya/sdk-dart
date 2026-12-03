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

import 'notification_type.dart';
import 'webhook_delivery_attempt.dart';
import 'webhook_delivery_outcome.dart';
import 'webhook_delivery_recipient.dart';
import 'webhook_delivery_trigger_kind.dart';
import 'webhook_destination_kind.dart';
import 'webhook_event_type.dart';
import 'webhook_failure_class.dart';
import 'webhook_failure_kind.dart';

/// A delivery with every attempt made of it, the first one first.
final class WebhookDeliveryWithAttempts {
  /// Creates a `WebhookDeliveryWithAttempts` from the properties it is given.
  const WebhookDeliveryWithAttempts({
    required this.id,
    required this.event_id,
    required this.event_type,
    required this.destination,
    this.webhook_endpoint_id,
    this.recipient,
    this.notification,
    required this.trigger,
    this.trigger_id,
    required this.outcome,
    required this.attempt_count,
    this.last_attempt_at,
    required this.next_attempt_at,
    this.failure_kind,
    this.failure_class,
    this.response_status,
    required this.created_at,
    required this.attempts,
  });

  /// Identifier of the delivery.
  final core.String id;

  /// Identifier of the event delivered, which `getOrganizationWebhookEvent`
  /// reads.
  final core.String event_id;

  /// The type of the event delivered.
  final WebhookEventType event_type;

  /// Where the delivery goes.
  final WebhookDestinationKind destination;

  /// Identifier of the endpoint, on a delivery to an endpoint.
  final core.String? webhook_endpoint_id;

  /// The person the email went to, on a notification email.
  final WebhookDeliveryRecipient? recipient;

  /// Which notification the email was, on a notification email.
  final NotificationType? notification;

  /// What started the delivery.
  final WebhookDeliveryTriggerKind trigger;

  /// Identifier of the resend, test or redelivery that started the delivery,
  /// the `id` `postOrganizationWebhookDelivery` answered. Absent when the event
  /// itself started it.
  final core.String? trigger_id;

  /// Where the delivery stands.
  final WebhookDeliveryOutcome outcome;

  /// How many attempts were made, the canceled ones left out.
  final core.int attempt_count;

  /// When the last attempt was made. Absent before the first.
  final core.DateTime? last_attempt_at;

  /// When the next attempt is due, null when none is: the delivery succeeded,
  /// was exhausted or canceled.
  final core.DateTime? next_attempt_at;

  /// How the last attempt failed, present while that attempt is a failure.
  final WebhookFailureKind? failure_kind;

  /// Whose the last attempt's failure is, present beside `failure_kind`.
  final WebhookFailureClass? failure_class;

  /// The HTTP status the endpoint answered the last attempt with, on a delivery
  /// to an endpoint that answered at all.
  final core.int? response_status;

  /// When the delivery was started.
  final core.DateTime created_at;

  /// Every attempt of the delivery, in the order they were due, a canceled one
  /// included. At most one per step of the delivery schedule.
  final core.List<WebhookDeliveryAttempt> attempts;

  /// Reads a `WebhookDeliveryWithAttempts` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryWithAttempts fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryWithAttempts(
      id: wire.field(map, 'id', wire.string),
      event_id: wire.field(map, 'event_id', wire.string),
      event_type: wire.field(map, 'event_type', WebhookEventType.fromJson),
      destination: wire.field(
        map,
        'destination',
        WebhookDestinationKind.fromJson,
      ),
      webhook_endpoint_id: wire.fieldOrNull(
        map,
        'webhook_endpoint_id',
        wire.string,
      ),
      recipient: wire.fieldOrNull(
        map,
        'recipient',
        WebhookDeliveryRecipient.fromJson,
      ),
      notification: wire.fieldOrNull(
        map,
        'notification',
        NotificationType.fromJson,
      ),
      trigger: wire.field(map, 'trigger', WebhookDeliveryTriggerKind.fromJson),
      trigger_id: wire.fieldOrNull(map, 'trigger_id', wire.string),
      outcome: wire.field(map, 'outcome', WebhookDeliveryOutcome.fromJson),
      attempt_count: wire.field(map, 'attempt_count', wire.integer),
      last_attempt_at: wire.fieldOrNull(map, 'last_attempt_at', wire.dateTime),
      next_attempt_at: wire.fieldOrNull(map, 'next_attempt_at', wire.dateTime),
      failure_kind: wire.fieldOrNull(
        map,
        'failure_kind',
        WebhookFailureKind.fromJson,
      ),
      failure_class: wire.fieldOrNull(
        map,
        'failure_class',
        WebhookFailureClass.fromJson,
      ),
      response_status: wire.fieldOrNull(map, 'response_status', wire.integer),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      attempts: wire.field(
        map,
        'attempts',
        wire.listOf(WebhookDeliveryAttempt.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'event_id': event_id,
    'event_type': event_type,
    'destination': destination,
    'webhook_endpoint_id': ?webhook_endpoint_id,
    'recipient': ?recipient?.toJson(),
    'notification': ?notification,
    'trigger': trigger,
    'trigger_id': ?trigger_id,
    'outcome': outcome,
    'attempt_count': attempt_count,
    'last_attempt_at': ?wire.orNull(last_attempt_at, wire.writeDateTime),
    'next_attempt_at': wire.orNull(next_attempt_at, wire.writeDateTime),
    'failure_kind': ?failure_kind,
    'failure_class': ?failure_class,
    'response_status': ?response_status,
    'created_at': wire.writeDateTime(created_at),
    'attempts': [for (final e0 in attempts) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryWithAttempts &&
          other.id == id &&
          other.event_id == event_id &&
          other.event_type == event_type &&
          other.destination == destination &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.recipient == recipient &&
          other.notification == notification &&
          other.trigger == trigger &&
          other.trigger_id == trigger_id &&
          other.outcome == outcome &&
          other.attempt_count == attempt_count &&
          other.last_attempt_at == last_attempt_at &&
          other.next_attempt_at == next_attempt_at &&
          other.failure_kind == failure_kind &&
          other.failure_class == failure_class &&
          other.response_status == response_status &&
          other.created_at == created_at &&
          wire.same(other.attempts, attempts));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    event_id,
    event_type,
    destination,
    webhook_endpoint_id,
    recipient,
    notification,
    trigger,
    trigger_id,
    outcome,
    attempt_count,
    last_attempt_at,
    next_attempt_at,
    failure_kind,
    failure_class,
    response_status,
    created_at,
    wire.hashOf(attempts),
  ]);
}
