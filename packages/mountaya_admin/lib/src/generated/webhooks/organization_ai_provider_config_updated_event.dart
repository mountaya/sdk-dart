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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'organization_ai_provider_config_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.ai_provider_config.updated`: An AI provider configuration
/// changed.
///
/// An organization's AI provider configuration was written: its model, its
/// credential or its base URL.
///
/// `data.object` is an `AiProviderConfigEventObject`.
/// `data.previous_attributes` carries the former value of each of `model` and
/// `credential_hint` that changed.
///
/// Recorded by:
/// - `organization.ai_provider_config.update`, triggered by
///   `patchOrganizationAiProviderConfig`. When the model or the base URL
///   changes, or when a credential is sent, which replaces the one stored. A
///   request sending the model and the base URL already held, and no
///   credential, writes nothing and records nothing.
final class OrganizationAiProviderConfigUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationAiProviderConfigUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `AiProviderConfigEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.AiProviderConfigEventObject,
    OrganizationAiProviderConfigUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `AiProviderConfigEventObject`. It throws a `FormatException` where
  /// its previous attributes do not read.
  static OrganizationAiProviderConfigUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.AiProviderConfigEventObject) {
      return null;
    }
    return OrganizationAiProviderConfigUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationAiProviderConfigUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
