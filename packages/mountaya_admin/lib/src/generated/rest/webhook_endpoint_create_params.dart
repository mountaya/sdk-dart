// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

/// A webhook endpoint to create: where Mountaya delivers, and which event types
/// it is sent.
final class WebhookEndpointCreateParams {
  /// Creates a `WebhookEndpointCreateParams` from the properties it is given.
  const WebhookEndpointCreateParams({
    required this.url,
    this.description,
    required this.enabled_events,
  });

  /// The URL Mountaya delivers to. It is `https`, written in printable ASCII,
  /// at most 2048 characters, with no credentials before its host and no
  /// fragment, its host, port included, at most 259 characters; and that host
  /// resolves to a public address: a private, loopback or link-local one is a
  /// `400` naming `url`, and so is one that cannot be resolved.
  final rfc3986.Url url;

  /// What the endpoint is for, at most 100 characters, trimmed. Omitted, the
  /// endpoint has none.
  final core.String? description;

  /// The event types the endpoint is sent: each a member of `WebhookEventType`,
  /// a family followed by `.*`, or `*` for every public type, those added later
  /// included. A type or a family the contract does not publish is a `400`
  /// naming its position.
  final core.List<core.String> enabled_events;

  /// Reads a `WebhookEndpointCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEndpointCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEndpointCreateParams(
      url: wire.field(map, 'url', wire.url),
      description: wire.fieldOrNull(map, 'description', wire.string),
      enabled_events: wire.field(
        map,
        'enabled_events',
        wire.listOf(wire.string),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'url': wire.writeUrl(url),
    'description': ?description,
    'enabled_events': enabled_events,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEndpointCreateParams &&
          other.url == url &&
          other.description == description &&
          wire.same(other.enabled_events, enabled_events));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([url, description, wire.hashOf(enabled_events)]);
}
