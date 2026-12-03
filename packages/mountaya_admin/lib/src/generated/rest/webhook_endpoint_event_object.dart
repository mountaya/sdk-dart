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

import 'webhook_endpoint_disabled_reason.dart';
import 'webhook_endpoint_status.dart';
import 'webhook_event_object.dart';

/// A webhook endpoint as a webhook event carries it: its identifiers, the host
/// of its URL, its status and its version. Its URL is never carried, since a
/// receiver's URL is often a credential of its own, and neither are its secret
/// and the event types it is sent: `getOrganizationWebhookEndpoint` reads them.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class WebhookEndpointEventObject implements WebhookEventObject {
  /// Creates a `WebhookEndpointEventObject` from the properties it is given.
  const WebhookEndpointEventObject({
    required this.id,
    required this.organization_id,
    required this.host,
    required this.status,
    this.disabled_reason,
    required this.failing_since,
    required this.version,
    required this.created_at,
    required this.updated_at,
  });

  /// The kind of object this is, always `organization.webhook_endpoint`: the
  /// family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.webhook_endpoint`, the value naming this member
  /// of its union, which the type writes itself.
  core.String get object => 'organization.webhook_endpoint';

  /// Identifier of the endpoint.
  final core.String id;

  /// Identifier of the organization the endpoint belongs to.
  final core.String organization_id;

  /// The host of the URL Mountaya delivers the endpoint's events to, with its
  /// port when the URL names one: never its path, its query or the credentials
  /// it may carry, which a receiver's URL often uses as its secret.
  final core.String host;

  /// Whether Mountaya delivers to the endpoint once this change was made.
  final WebhookEndpointStatus status;

  /// Why the endpoint is disabled. Present while it is.
  final WebhookEndpointDisabledReason? disabled_reason;

  /// When the endpoint's run of failed deliveries began, null while its last
  /// delivery succeeded.
  final core.DateTime? failing_since;

  /// The endpoint's version once this change was made. It climbs with every
  /// change to the endpoint's configuration and status, so of two events about
  /// one endpoint the one carrying the higher `version` is the later state:
  /// events are not delivered in order. Its health, `failing_since`, does not
  /// move it: a delivery failing or succeeding again changes no configuration,
  /// and a change asked with the endpoint's `etag` is never refused for it.
  final core.int version;

  /// When the endpoint was created.
  final core.DateTime created_at;

  /// When the endpoint's configuration or status last changed. Its health,
  /// `failing_since`, does not move it.
  final core.DateTime updated_at;

  /// Reads a `WebhookEndpointEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEndpointEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEndpointEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      host: wire.field(map, 'host', wire.string),
      status: wire.field(map, 'status', WebhookEndpointStatus.fromJson),
      disabled_reason: wire.fieldOrNull(
        map,
        'disabled_reason',
        WebhookEndpointDisabledReason.fromJson,
      ),
      failing_since: wire.fieldOrNull(map, 'failing_since', wire.dateTime),
      version: wire.field(map, 'version', wire.integer),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'host': host,
    'status': status,
    'disabled_reason': ?disabled_reason,
    'failing_since': wire.orNull(failing_since, wire.writeDateTime),
    'version': version,
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEndpointEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.host == host &&
          other.status == status &&
          other.disabled_reason == disabled_reason &&
          other.failing_since == failing_since &&
          other.version == version &&
          other.created_at == created_at &&
          other.updated_at == updated_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    host,
    status,
    disabled_reason,
    failing_since,
    version,
    created_at,
    updated_at,
  ]);
}
