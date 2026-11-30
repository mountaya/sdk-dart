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

import 'ai_credential_field.dart';
import 'ai_provider.dart';

/// One provider's entry in the AI provider catalog: the provider id, a display
/// label, the model ids selectable for it, the default among them, and the
/// credential fields it requires. The catalog is the same for every caller and
/// drives the configuration picker.
final class AiProviderCatalog {
  /// Creates an `AiProviderCatalog` from the properties it is given.
  const AiProviderCatalog({
    required this.provider,
    required this.label,
    required this.models,
    required this.default_model,
    required this.credential_fields,
  });

  /// Stable identifier of the provider, and the value
  /// `postOrganizationAiProviderConfig` takes.
  final AiProvider provider;

  /// The provider's name as a person reads it. For display only; branch on
  /// `provider`.
  final core.String label;

  /// The allow-list of model ids selectable for this provider.
  final core.List<core.String> models;

  /// The model id a fresh configuration seeds to: the one the picker preselects
  /// and the co-pilot falls back to. Always one of models.
  final core.String default_model;

  /// The credential inputs this provider requires, in display order.
  final core.List<AiCredentialField> credential_fields;

  /// Reads an `AiProviderCatalog` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AiProviderCatalog fromJson(core.Object? json) {
    final map = wire.object(json);
    return AiProviderCatalog(
      provider: wire.field(map, 'provider', AiProvider.fromJson),
      label: wire.field(map, 'label', wire.string),
      models: wire.field(map, 'models', wire.listOf(wire.string)),
      default_model: wire.field(map, 'default_model', wire.string),
      credential_fields: wire.field(
        map,
        'credential_fields',
        wire.listOf(AiCredentialField.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'provider': provider,
    'label': label,
    'models': models,
    'default_model': default_model,
    'credential_fields': [for (final e0 in credential_fields) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiProviderCatalog &&
          other.provider == provider &&
          other.label == label &&
          wire.same(other.models, models) &&
          other.default_model == default_model &&
          wire.same(other.credential_fields, credential_fields));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    provider,
    label,
    wire.hashOf(models),
    default_model,
    wire.hashOf(credential_fields),
  ]);
}
