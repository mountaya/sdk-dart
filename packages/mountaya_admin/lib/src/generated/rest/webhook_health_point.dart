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

import 'webhook_health_failure.dart';

/// One point of a webhook reliability report's series: the figures of one hour
/// or one day.
final class WebhookHealthPoint {
  /// Creates a `WebhookHealthPoint` from the properties it is given.
  const WebhookHealthPoint({
    required this.events_recorded,
    required this.attempts_due,
    required this.attempts_made,
    required this.availability,
    required this.dispatch_delay_p50_ms,
    required this.dispatch_delay_p95_ms,
    required this.dispatched_within_60s,
    required this.first_attempt_success_rate,
    required this.eventual_success_rate,
    required this.response_time_p50_ms,
    required this.response_time_p95_ms,
    required this.deliveries_succeeded,
    required this.deliveries_pending,
    required this.deliveries_exhausted,
    required this.deliveries_canceled,
    required this.failures,
    required this.start_at,
  });

  /// The public events recorded, whether or not anything was sent them.
  final core.int events_recorded;

  /// The attempts the delivery schedule made due.
  final core.int attempts_due;

  /// The attempts made.
  final core.int attempts_made;

  /// Mountaya's service availability: the share of the attempts due that were
  /// made on schedule with no failure of Mountaya's. A receiver's failure
  /// counts here as an attempt made; only a failure classed `mountaya` and an
  /// attempt made late lower it.
  final core.double? availability;

  /// The median time from an event being recorded to its first attempt, in
  /// milliseconds.
  final core.int? dispatch_delay_p50_ms;

  /// The 95th percentile of the time from an event being recorded to its first
  /// attempt, in milliseconds.
  final core.int? dispatch_delay_p95_ms;

  /// The share of the deliveries whose first attempt was made within 60 seconds
  /// of the event.
  final core.double? dispatched_within_60s;

  /// The share of the deliveries that succeeded at their first attempt.
  final core.double? first_attempt_success_rate;

  /// The share of the deliveries settled in the span that succeeded, at any
  /// attempt.
  final core.double? eventual_success_rate;

  /// The median time an endpoint took to answer an attempt, in milliseconds.
  /// Notification emails are left out.
  final core.int? response_time_p50_ms;

  /// The 95th percentile of the time an endpoint took to answer an attempt, in
  /// milliseconds. Notification emails are left out.
  final core.int? response_time_p95_ms;

  /// The deliveries that succeeded.
  final core.int deliveries_succeeded;

  /// The deliveries still unsettled at the end of the span: waiting for an
  /// attempt, or for a retry.
  final core.int deliveries_pending;

  /// The deliveries whose every attempt failed.
  final core.int deliveries_exhausted;

  /// The deliveries canceled because their endpoint was disabled or deleted.
  final core.int deliveries_canceled;

  /// The failed attempts, one entry per kind that happened, the most frequent
  /// first.
  final core.List<WebhookHealthFailure> failures;

  /// When the hour or the day the point covers begins, in UTC.
  final core.DateTime start_at;

  /// Reads a `WebhookHealthPoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WebhookHealthPoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookHealthPoint(
      events_recorded: wire.field(map, 'events_recorded', wire.integer),
      attempts_due: wire.field(map, 'attempts_due', wire.integer),
      attempts_made: wire.field(map, 'attempts_made', wire.integer),
      availability: wire.fieldOrNull(map, 'availability', wire.number),
      dispatch_delay_p50_ms: wire.fieldOrNull(
        map,
        'dispatch_delay_p50_ms',
        wire.integer,
      ),
      dispatch_delay_p95_ms: wire.fieldOrNull(
        map,
        'dispatch_delay_p95_ms',
        wire.integer,
      ),
      dispatched_within_60s: wire.fieldOrNull(
        map,
        'dispatched_within_60s',
        wire.number,
      ),
      first_attempt_success_rate: wire.fieldOrNull(
        map,
        'first_attempt_success_rate',
        wire.number,
      ),
      eventual_success_rate: wire.fieldOrNull(
        map,
        'eventual_success_rate',
        wire.number,
      ),
      response_time_p50_ms: wire.fieldOrNull(
        map,
        'response_time_p50_ms',
        wire.integer,
      ),
      response_time_p95_ms: wire.fieldOrNull(
        map,
        'response_time_p95_ms',
        wire.integer,
      ),
      deliveries_succeeded: wire.field(
        map,
        'deliveries_succeeded',
        wire.integer,
      ),
      deliveries_pending: wire.field(map, 'deliveries_pending', wire.integer),
      deliveries_exhausted: wire.field(
        map,
        'deliveries_exhausted',
        wire.integer,
      ),
      deliveries_canceled: wire.field(map, 'deliveries_canceled', wire.integer),
      failures: wire.field(
        map,
        'failures',
        wire.listOf(WebhookHealthFailure.fromJson),
      ),
      start_at: wire.field(map, 'start_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'events_recorded': events_recorded,
    'attempts_due': attempts_due,
    'attempts_made': attempts_made,
    'availability': availability,
    'dispatch_delay_p50_ms': dispatch_delay_p50_ms,
    'dispatch_delay_p95_ms': dispatch_delay_p95_ms,
    'dispatched_within_60s': dispatched_within_60s,
    'first_attempt_success_rate': first_attempt_success_rate,
    'eventual_success_rate': eventual_success_rate,
    'response_time_p50_ms': response_time_p50_ms,
    'response_time_p95_ms': response_time_p95_ms,
    'deliveries_succeeded': deliveries_succeeded,
    'deliveries_pending': deliveries_pending,
    'deliveries_exhausted': deliveries_exhausted,
    'deliveries_canceled': deliveries_canceled,
    'failures': [for (final e0 in failures) e0.toJson()],
    'start_at': wire.writeDateTime(start_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookHealthPoint &&
          other.events_recorded == events_recorded &&
          other.attempts_due == attempts_due &&
          other.attempts_made == attempts_made &&
          other.availability == availability &&
          other.dispatch_delay_p50_ms == dispatch_delay_p50_ms &&
          other.dispatch_delay_p95_ms == dispatch_delay_p95_ms &&
          other.dispatched_within_60s == dispatched_within_60s &&
          other.first_attempt_success_rate == first_attempt_success_rate &&
          other.eventual_success_rate == eventual_success_rate &&
          other.response_time_p50_ms == response_time_p50_ms &&
          other.response_time_p95_ms == response_time_p95_ms &&
          other.deliveries_succeeded == deliveries_succeeded &&
          other.deliveries_pending == deliveries_pending &&
          other.deliveries_exhausted == deliveries_exhausted &&
          other.deliveries_canceled == deliveries_canceled &&
          wire.same(other.failures, failures) &&
          other.start_at == start_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    events_recorded,
    attempts_due,
    attempts_made,
    availability,
    dispatch_delay_p50_ms,
    dispatch_delay_p95_ms,
    dispatched_within_60s,
    first_attempt_success_rate,
    eventual_success_rate,
    response_time_p50_ms,
    response_time_p95_ms,
    deliveries_succeeded,
    deliveries_pending,
    deliveries_exhausted,
    deliveries_canceled,
    wire.hashOf(failures),
    start_at,
  ]);
}
