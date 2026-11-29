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

/// `organization.webhook_endpoint.deleted`: A webhook endpoint was deleted.
///
/// A webhook endpoint was deleted, and nothing is delivered to it from then on.
///
/// `data.object` is an `WebhookEndpointEventObject`.
///
/// Recorded by:
/// - `organization.webhook_endpoint.delete`, triggered by
///   `deleteOrganizationWebhookEndpoint` or a change made in Mountaya's web
///   application. Always.
final class OrganizationWebhookEndpointDeletedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationWebhookEndpointDeletedEvent({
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
  static OrganizationWebhookEndpointDeletedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.WebhookEndpointEventObject) {
      return null;
    }
    return OrganizationWebhookEndpointDeletedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
