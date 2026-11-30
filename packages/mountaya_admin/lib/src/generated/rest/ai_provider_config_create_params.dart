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
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

import 'ai_provider.dart';

/// An organization's AI provider configuration for the studio co-pilot, created
/// when it has none. The credential is write-only: it is accepted here,
/// encrypted at rest, and never returned by any operation. Only owners and
/// admins may submit it.
final class AiProviderConfigCreateParams {
  /// Creates an `AiProviderConfigCreateParams` from the properties it is given.
  const AiProviderConfigCreateParams({
    required this.provider,
    required this.model,
    this.base_url,
    required this.credential,
  });

  /// The AI provider to use. It cannot be changed afterwards: delete the
  /// configuration and create one to switch providers.
  final AiProvider provider;

  /// The model id to use. It must be one of the provider's models in the
  /// catalog `getAiProviders` returns, which is what decides whether a value is
  /// accepted; the ceiling below is the envelope bound, not the vocabulary.
  final core.String model;

  /// A provider API base URL override, for routing completions through a
  /// gateway of the organization's own. Optional and not nullable: omit it to
  /// use the provider's default endpoint.
  ///
  /// Must be an absolute `https` URL on a public host, with no credentials in
  /// the URL and no query or fragment. Requests to this endpoint carry the
  /// configured provider credential, so plaintext `http`, loopback and private
  /// addresses, and internal-only names are all refused.
  final rfc3986.Url? base_url;

  /// The provider credential as a set of named fields. Each provider declares
  /// the fields it requires in the catalog `getAiProviders` returns; read them
  /// from there rather than assuming a shape. Every field the catalog names is
  /// sent, each non-empty, or the missing ones are a `400`; a field the catalog
  /// does not name is a `400` naming it. Write-only: never returned by any
  /// operation; a read answers with `credential_hint` instead.
  ///
  /// At most eight fields, each named in snake_case and holding at most 4096
  /// characters.
  ///
  /// A request sends it, and the server never answers it.
  final core.Map<core.String, core.String> credential;

  /// Reads an `AiProviderConfigCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AiProviderConfigCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return AiProviderConfigCreateParams(
      provider: wire.field(map, 'provider', AiProvider.fromJson),
      model: wire.field(map, 'model', wire.string),
      base_url: wire.fieldOrNull(map, 'base_url', wire.url),
      credential: wire.field(map, 'credential', wire.mapOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'provider': provider,
    'model': model,
    'base_url': ?wire.orNull(base_url, wire.writeUrl),
    'credential': credential,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiProviderConfigCreateParams &&
          other.provider == provider &&
          other.model == model &&
          other.base_url == base_url &&
          wire.same(other.credential, credential));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([provider, model, base_url, wire.hashOf(credential)]);
}
