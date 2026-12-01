// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_destination_kind.dart';
import 'webhook_endpoint_status.dart';

/// One destination's line of a webhook reliability report: an endpoint, or the
/// organization's notification emails taken together.
final class WebhookHealthDestination {
  /// Creates a `WebhookHealthDestination` from the properties it is given.
  const WebhookHealthDestination({
    required this.destination,
    this.webhook_endpoint_id,
    this.status,
    this.failing_since,
    required this.last_success_at,
    required this.attempts_made,
    required this.first_attempt_success_rate,
    required this.eventual_success_rate,
    required this.deliveries_exhausted,
  });

  /// Which kind of destination the line is.
  final WebhookDestinationKind destination;

  /// Identifier of the endpoint, on an endpoint's line.
  final core.String? webhook_endpoint_id;

  /// Whether Mountaya delivers to the endpoint, on an endpoint's line. Absent
  /// on the line of an endpoint the organization has deleted, which a report
  /// narrowed to it still carries.
  final WebhookEndpointStatus? status;

  /// When the endpoint's run of failed deliveries began, on an endpoint's line,
  /// null while its last delivery succeeded.
  final core.DateTime? failing_since;

  /// When a delivery to the destination last succeeded. An endpoint's is its
  /// own last success, however long ago, and null when it never had one; the
  /// notification emails' is null when none succeeded in the 13 months
  /// deliveries are kept.
  final core.DateTime? last_success_at;

  /// The attempts made to the destination in the span.
  final core.int attempts_made;

  /// The share of the destination's deliveries that succeeded at their first
  /// attempt, null when none was made.
  final core.double? first_attempt_success_rate;

  /// The share of the destination's deliveries settled in the span that
  /// succeeded, null when none settled.
  final core.double? eventual_success_rate;

  /// The destination's deliveries whose every attempt failed.
  final core.int deliveries_exhausted;

  /// Reads a `WebhookHealthDestination` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookHealthDestination fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookHealthDestination(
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
      status: wire.fieldOrNull(map, 'status', WebhookEndpointStatus.fromJson),
      failing_since: wire.fieldOrNull(map, 'failing_since', wire.dateTime),
      last_success_at: wire.fieldOrNull(map, 'last_success_at', wire.dateTime),
      attempts_made: wire.field(map, 'attempts_made', wire.integer),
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
      deliveries_exhausted: wire.field(
        map,
        'deliveries_exhausted',
        wire.integer,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'destination': destination,
    'webhook_endpoint_id': ?webhook_endpoint_id,
    'status': ?status,
    'failing_since': ?wire.orNull(failing_since, wire.writeDateTime),
    'last_success_at': wire.orNull(last_success_at, wire.writeDateTime),
    'attempts_made': attempts_made,
    'first_attempt_success_rate': first_attempt_success_rate,
    'eventual_success_rate': eventual_success_rate,
    'deliveries_exhausted': deliveries_exhausted,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookHealthDestination &&
          other.destination == destination &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.status == status &&
          other.failing_since == failing_since &&
          other.last_success_at == last_success_at &&
          other.attempts_made == attempts_made &&
          other.first_attempt_success_rate == first_attempt_success_rate &&
          other.eventual_success_rate == eventual_success_rate &&
          other.deliveries_exhausted == deliveries_exhausted);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    destination,
    webhook_endpoint_id,
    status,
    failing_since,
    last_success_at,
    attempts_made,
    first_attempt_success_rate,
    eventual_success_rate,
    deliveries_exhausted,
  ]);
}
