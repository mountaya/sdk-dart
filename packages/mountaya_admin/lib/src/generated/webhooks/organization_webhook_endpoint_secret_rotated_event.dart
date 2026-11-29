// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.webhook_endpoint.secret_rotated`: A webhook endpoint's secret
/// was rotated.
///
/// A webhook endpoint's signing secret was replaced, signed in to Mountaya's
/// web application. Both secrets sign deliveries for up to 7 days.
///
/// `data.object` is an `WebhookEndpointEventObject`.
///
/// Recorded by:
/// - `organization.webhook_endpoint.secret.rotate`, triggered by a change made
///   in Mountaya's web application. Always.
final class OrganizationWebhookEndpointSecretRotatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationWebhookEndpointSecretRotatedEvent({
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
  static OrganizationWebhookEndpointSecretRotatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.WebhookEndpointEventObject) {
      return null;
    }
    return OrganizationWebhookEndpointSecretRotatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
