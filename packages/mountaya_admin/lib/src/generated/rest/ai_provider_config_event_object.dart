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

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'ai_provider.dart';
import 'webhook_event_object.dart';

/// An organization's AI provider configuration as a webhook event carries it:
/// the provider, the model, and the hint of the credential, which is never
/// carried.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class AiProviderConfigEventObject implements WebhookEventObject {
  /// Creates an `AiProviderConfigEventObject` from the properties it is given.
  const AiProviderConfigEventObject({
    required this.organization_id,
    required this.provider,
    required this.model,
    required this.credential_hint,
    required this.version,
  });

  /// The kind of object this is, always `organization.ai_provider_config`: the
  /// family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.ai_provider_config`, the value naming this
  /// member of its union, which the type writes itself.
  core.String get object => 'organization.ai_provider_config';

  /// Identifier of the organization the configuration belongs to.
  final core.String organization_id;

  /// The provider agent runs are routed through.
  final AiProvider provider;

  /// The provider's model agent runs use.
  final core.String model;

  /// The last four characters of the stored credential, as
  /// `getOrganizationAiProviderConfig` shows them, and empty for a credential
  /// shorter than 12 characters, of which four would be too large a part.
  final core.String credential_hint;

  /// The configuration's version once this change was made. It climbs with
  /// every change a read of the configuration shows, so of two events about one
  /// configuration the one carrying the higher `version` is the later state:
  /// events are not delivered in order. A delete is the configuration's last
  /// version change: `organization.ai_provider_config.deleted` carries a
  /// version past every one the configuration held, and below the one a
  /// configuration created afterwards starts at, so an event that arrives after
  /// the delete is never mistaken for the later state.
  final core.int version;

  /// Reads an `AiProviderConfigEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AiProviderConfigEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return AiProviderConfigEventObject(
      organization_id: wire.field(map, 'organization_id', wire.string),
      provider: wire.field(map, 'provider', AiProvider.fromJson),
      model: wire.field(map, 'model', wire.string),
      credential_hint: wire.field(map, 'credential_hint', wire.string),
      version: wire.field(map, 'version', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'organization_id': organization_id,
    'provider': provider,
    'model': model,
    'credential_hint': credential_hint,
    'version': version,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiProviderConfigEventObject &&
          other.organization_id == organization_id &&
          other.provider == provider &&
          other.model == model &&
          other.credential_hint == credential_hint &&
          other.version == version);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    organization_id,
    provider,
    model,
    credential_hint,
    version,
  ]);
}
