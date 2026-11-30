// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.webhook_endpoint.recovered`: A webhook endpoint reported
/// failing succeeded again.
///
/// A delivery succeeded to a webhook endpoint whose run of failed deliveries
/// was reported with `organization.webhook_endpoint.failing`: the run is over,
/// and `failing_since` is null again. A run that ends before it was reported
/// records nothing.
///
/// `data.object` is an `WebhookEndpointEventObject`. The event is a signal
/// about the endpoint's deliveries, not a change of the endpoint: it carries
/// the endpoint's `version` as it is, which it does not move, so it is read for
/// `failing_since` and ordered by `created_at`, never applied as a newer state
/// of the endpoint.
///
/// Recorded by:
/// - `organization.webhook_endpoint.monitor`, triggered by a schedule that runs
///   every hour, or by Mountaya itself, as each delivery attempt is recorded.
///   When a delivery succeeds to an endpoint whose run of failed deliveries was
///   reported failing.
final class OrganizationWebhookEndpointRecoveredEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationWebhookEndpointRecoveredEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `WebhookEndpointEventObject`.
  final WebhookEventPayloadData<
    admin_schema.WebhookEndpointEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `WebhookEndpointEventObject`.
  static OrganizationWebhookEndpointRecoveredEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.WebhookEndpointEventObject) {
      return null;
    }
    return OrganizationWebhookEndpointRecoveredEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
