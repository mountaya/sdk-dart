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

import 'webhook_attempt_outcome.dart';
import 'webhook_failure_class.dart';
import 'webhook_failure_kind.dart';

/// One attempt of a delivery: when it was due and made, how it ended, and what
/// the endpoint answered. Nothing an attempt records names how Mountaya made
/// it.
final class WebhookDeliveryAttempt {
  /// Creates a `WebhookDeliveryAttempt` from the properties it is given.
  const WebhookDeliveryAttempt({
    required this.attempt,
    required this.outcome,
    this.failure_kind,
    this.failure_class,
    required this.scheduled_at,
    this.attempted_at,
    this.duration_ms,
    this.response_status,
    this.response_body,
  });

  /// Which attempt it is, from 1, the `Mountaya-Delivery-Attempt` it was sent
  /// with.
  final core.int attempt;

  /// How the attempt ended.
  final WebhookAttemptOutcome outcome;

  /// How the attempt failed, present on a failed one.
  final WebhookFailureKind? failure_kind;

  /// Whose the failure is, present on a failed attempt.
  final WebhookFailureClass? failure_class;

  /// When the delivery schedule made the attempt due, a receiver's
  /// `Retry-After` included.
  final core.DateTime scheduled_at;

  /// When the attempt was made, absent on one canceled before it was.
  final core.DateTime? attempted_at;

  /// How long the endpoint took to answer, in milliseconds, on an attempt that
  /// reached it.
  final core.int? duration_ms;

  /// The HTTP status the endpoint answered, on an attempt it answered.
  final core.int? response_status;

  /// The first 2 KiB of the endpoint's answer, as it sent them, on an attempt
  /// it answered with a body. A notification email's attempt carries none.
  final core.String? response_body;

  /// Reads a `WebhookDeliveryAttempt` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookDeliveryAttempt fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookDeliveryAttempt(
      attempt: wire.field(map, 'attempt', wire.integer),
      outcome: wire.field(map, 'outcome', WebhookAttemptOutcome.fromJson),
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
      scheduled_at: wire.field(map, 'scheduled_at', wire.dateTime),
      attempted_at: wire.fieldOrNull(map, 'attempted_at', wire.dateTime),
      duration_ms: wire.fieldOrNull(map, 'duration_ms', wire.integer),
      response_status: wire.fieldOrNull(map, 'response_status', wire.integer),
      response_body: wire.fieldOrNull(map, 'response_body', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'attempt': attempt,
    'outcome': outcome,
    'failure_kind': ?failure_kind,
    'failure_class': ?failure_class,
    'scheduled_at': wire.writeDateTime(scheduled_at),
    'attempted_at': ?wire.orNull(attempted_at, wire.writeDateTime),
    'duration_ms': ?duration_ms,
    'response_status': ?response_status,
    'response_body': ?response_body,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookDeliveryAttempt &&
          other.attempt == attempt &&
          other.outcome == outcome &&
          other.failure_kind == failure_kind &&
          other.failure_class == failure_class &&
          other.scheduled_at == scheduled_at &&
          other.attempted_at == attempted_at &&
          other.duration_ms == duration_ms &&
          other.response_status == response_status &&
          other.response_body == response_body);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    attempt,
    outcome,
    failure_kind,
    failure_class,
    scheduled_at,
    attempted_at,
    duration_ms,
    response_status,
    response_body,
  ]);
}
