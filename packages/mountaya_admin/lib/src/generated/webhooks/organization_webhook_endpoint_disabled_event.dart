// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.webhook_endpoint.disabled`: A webhook endpoint was disabled.
///
/// A webhook endpoint was disabled: by a member, or by Mountaya after 72 hours
/// of failed deliveries. `disabled_reason` says which.
///
/// `data.object` is an `WebhookEndpointEventObject`.
///
/// Recorded by:
/// - `organization.webhook_endpoint.update`, triggered by
///   `patchOrganizationWebhookEndpoint` or a change made in Mountaya's web
///   application. When an enabled endpoint is disabled, with `disabled_reason`
///   `requested`.
/// - `organization.webhook_endpoint.monitor`, triggered by a schedule that runs
///   every hour. When every delivery to an endpoint has failed for 72 hours,
///   with `disabled_reason` `failing`.
final class OrganizationWebhookEndpointDisabledEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationWebhookEndpointDisabledEvent({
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
  static OrganizationWebhookEndpointDisabledEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.WebhookEndpointEventObject) {
      return null;
    }
    return OrganizationWebhookEndpointDisabledEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
