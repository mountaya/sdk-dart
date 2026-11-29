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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'organization_webhook_endpoint_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.webhook_endpoint.updated`: A webhook endpoint changed.
///
/// A webhook endpoint's URL, description or event types were written.
///
/// `data.object` is an `WebhookEndpointEventObject`. `data.previous_attributes`
/// carries the former `host` when the URL moved to another host: a URL changed
/// on the same host carries none, since the URL itself is never carried.
///
/// Recorded by:
/// - `organization.webhook_endpoint.update`, triggered by
///   `patchOrganizationWebhookEndpoint` or a change made in Mountaya's web
///   application. When its URL, description or event types are written.
final class OrganizationWebhookEndpointUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationWebhookEndpointUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `WebhookEndpointEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.WebhookEndpointEventObject,
    OrganizationWebhookEndpointUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `WebhookEndpointEventObject`. It throws a `FormatException` where
  /// its previous attributes do not read.
  static OrganizationWebhookEndpointUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.WebhookEndpointEventObject) {
      return null;
    }
    return OrganizationWebhookEndpointUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationWebhookEndpointUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
