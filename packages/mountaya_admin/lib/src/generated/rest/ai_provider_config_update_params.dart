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

/// A change to an organization's AI provider configuration, merged into what is
/// stored: a field left out keeps its value. The provider is not among the
/// fields: delete the configuration and create one to switch providers. Only
/// owners and admins may submit it.
final class AiProviderConfigUpdateParams {
  /// Creates an `AiProviderConfigUpdateParams` from the properties it is given.
  ///
  /// `base_url` is a setter, assigned in a cascade after the type is built.
  AiProviderConfigUpdateParams({this.model, this.credential});

  /// The model id to use, one of the provider's models in the catalog
  /// `getAiProviders` returns. Optional and not nullable: omit it to keep the
  /// current model.
  final core.String? model;

  /// A provider API base URL override, held to the rules
  /// `AiProviderConfigCreateParams` states for it. Omit it to keep the current
  /// one, and send null to clear it, which routes completions to the provider's
  /// default endpoint again.
  ///
  /// Requests to this endpoint carry the stored credential, so moving them to a
  /// new host is a change only someone holding that credential may make: a URL
  /// other than the one stored must come with `credential` in the same request,
  /// and without it the update is a `400` with one entry at `["credential"]`
  /// and nothing is changed. Null, which sends completions back to the
  /// provider's own endpoint, and the URL already stored need no credential.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  rfc3986.Url? get base_url => _base_url?.value;

  /// Assigns `base_url`, `null` included, which is then sent.
  set base_url(rfc3986.Url? value) =>
      _base_url = wire.Assigned<rfc3986.Url?>(value);

  wire.Assigned<rfc3986.Url?>? _base_url;

  /// A new provider credential, which REPLACES the stored one whole: every
  /// field the catalog names for the configured provider is sent, each
  /// non-empty, as on a create. Optional and not nullable: omit it to keep the
  /// stored credential, so the model can be changed without sending the key
  /// again. A `base_url` changed to a new URL is the exception, and requires
  /// it. Write-only: never returned by any operation.
  ///
  /// At most eight fields, each named in snake_case and holding at most 4096
  /// characters.
  ///
  /// A request sends it, and the server never answers it.
  final core.Map<core.String, core.String>? credential;

  /// Reads an `AiProviderConfigUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static AiProviderConfigUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = AiProviderConfigUpdateParams(
      model: wire.fieldOrNull(map, 'model', wire.string),
      credential: wire.fieldOrNull(map, 'credential', wire.mapOf(wire.string)),
    );
    if (map.containsKey('base_url')) {
      result.base_url = wire.fieldOrNull(map, 'base_url', wire.url);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'model': ?model,
    if (_base_url case final assigned?)
      'base_url': wire.orNull(assigned.value, wire.writeUrl),
    'credential': ?credential,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiProviderConfigUpdateParams &&
          other.model == model &&
          other._base_url == _base_url &&
          wire.same(other.credential, credential));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([model, _base_url, wire.hashOf(credential)]);
}
