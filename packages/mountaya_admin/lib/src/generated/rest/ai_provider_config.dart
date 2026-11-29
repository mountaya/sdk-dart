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
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

import 'ai_provider.dart';

/// The masked read view of an organization's AI provider configuration for the
/// studio co-pilot. It never contains the credential: it carries the provider,
/// the model, the base URL override if one is set, and a non-sensitive hint
/// (the last four characters of the key) so an admin can recognize which key is
/// in place. An organization with none configured reads `null` rather than this
/// object, and cannot start an agent run.
final class AiProviderConfig {
  /// Creates an `AiProviderConfig` from the properties it is given.
  const AiProviderConfig({
    required this.provider,
    required this.model,
    required this.base_url,
    required this.credential_hint,
    required this.etag,
  });

  /// The configured provider. It cannot be changed in place: delete the
  /// configuration and create one to switch providers.
  final AiProvider provider;

  /// The configured model id, one of the provider's models in the catalog
  /// `getAiProviders` returns.
  final core.String model;

  /// The provider API base URL override, an absolute `https` URL, or null when
  /// completions go to the provider's default endpoint.
  final rfc3986.Url? base_url;

  /// A non-sensitive fragment of the configured credential, the last four
  /// characters of the provider key, shown so an admin can recognize the key
  /// without revealing it. Empty for a key shorter than 12 characters, of which
  /// four would be too large a part.
  final core.String credential_hint;

  /// The version of the configuration, the one the `ETag` of a read of it
  /// carries, opaque and compared whole. Send it as `If-Match` to make
  /// `patchOrganizationAiProviderConfig` or
  /// `deleteOrganizationAiProviderConfig` conditional.
  final core.String etag;

  /// Reads an `AiProviderConfig` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AiProviderConfig fromJson(core.Object? json) {
    final map = wire.object(json);
    return AiProviderConfig(
      provider: wire.field(map, 'provider', AiProvider.fromJson),
      model: wire.field(map, 'model', wire.string),
      base_url: wire.fieldOrNull(map, 'base_url', wire.url),
      credential_hint: wire.field(map, 'credential_hint', wire.string),
      etag: wire.field(map, 'etag', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'provider': provider,
    'model': model,
    'base_url': base_url,
    'credential_hint': credential_hint,
    'etag': etag,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiProviderConfig &&
          other.provider == provider &&
          other.model == model &&
          other.base_url == base_url &&
          other.credential_hint == credential_hint &&
          other.etag == etag);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([provider, model, base_url, credential_hint, etag]);
}
