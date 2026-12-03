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

import 'package:mountaya_client/src/generated/rest/relation_to_user.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

import 'webhook_endpoint_disabled_reason.dart';
import 'webhook_endpoint_status.dart';

/// A webhook endpoint as `postOrganizationWebhookEndpoint` answers it: the
/// endpoint, and the secret its deliveries are signed with. This is the one
/// answer that carries the secret, and it is never kept for the request's
/// `Idempotency-Key`, so store it before anything else.
final class WebhookEndpointWithSecret {
  /// Creates a `WebhookEndpointWithSecret` from the properties it is given.
  const WebhookEndpointWithSecret({
    required this.id,
    required this.organization_id,
    required this.url,
    required this.description,
    required this.enabled_events,
    required this.status,
    required this.disabled_reason,
    required this.disabled_at,
    required this.failing_since,
    required this.etag,
    required this.created_by,
    required this.created_at,
    required this.updated_at,
    required this.secret,
  });

  /// Identifier of the endpoint, the `webhook_endpoint_id` a delivery names.
  final core.String id;

  /// Identifier of the organization the endpoint belongs to.
  final core.String organization_id;

  /// The URL Mountaya delivers to: `https`, on a host that resolves to a public
  /// address, answered within 10 seconds. A redirect is never followed.
  final rfc3986.Url url;

  /// What the endpoint is for, as the organization wrote it, null when it has
  /// none.
  final core.String? description;

  /// The event types the endpoint is sent: each a member of `WebhookEventType`,
  /// a family followed by `.*` for every type of the family, such as
  /// `organization.member.*`, or `*` for every public type, those added to the
  /// contract later included.
  final core.List<core.String> enabled_events;

  /// Whether Mountaya delivers to the endpoint.
  final WebhookEndpointStatus status;

  /// Why the endpoint is disabled, null while it is enabled.
  final WebhookEndpointDisabledReason? disabled_reason;

  /// When the endpoint was disabled, null while it is enabled.
  final core.DateTime? disabled_at;

  /// When the endpoint's run of failed deliveries began, null while its last
  /// delivery succeeded. At 24 hours Mountaya records
  /// `organization.webhook_endpoint.failing` and emails the organization's
  /// owners and admins; at 72 hours it disables the endpoint. A delivery that
  /// succeeds after the run was reported records
  /// `organization.webhook_endpoint.recovered`. Read it before enabling a
  /// disabled endpoint again, which clears it, to redeliver from it.
  final core.DateTime? failing_since;

  /// The version of the endpoint, the one the `ETag` of a read of it carries,
  /// opaque and compared whole. It moves on every change to the endpoint's
  /// configuration and status, and never with its health: a delivery failing or
  /// succeeding again moves `failing_since` and leaves it as it is. Send it as
  /// `If-Match` to make `patchOrganizationWebhookEndpoint` or
  /// `deleteOrganizationWebhookEndpoint` conditional.
  final core.String etag;

  /// The member who created the endpoint, null when their account has been
  /// deleted.
  final RelationToUser? created_by;

  /// When the endpoint was created.
  final core.DateTime created_at;

  /// When the endpoint's configuration or status last changed. Its health,
  /// `failing_since`, does not move it.
  final core.DateTime updated_at;

  /// The endpoint's signing secret: `whsk_` and 64 lowercase hexadecimal
  /// characters. Every delivery's `Mountaya-Signature` is the HMAC-SHA256 of
  /// the delivery keyed by it, as that header says. It is shown here once.
  final core.String secret;

  /// Reads a `WebhookEndpointWithSecret` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEndpointWithSecret fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEndpointWithSecret(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      url: wire.field(map, 'url', wire.url),
      description: wire.fieldOrNull(map, 'description', wire.string),
      enabled_events: wire.field(
        map,
        'enabled_events',
        wire.listOf(wire.string),
      ),
      status: wire.field(map, 'status', WebhookEndpointStatus.fromJson),
      disabled_reason: wire.fieldOrNull(
        map,
        'disabled_reason',
        WebhookEndpointDisabledReason.fromJson,
      ),
      disabled_at: wire.fieldOrNull(map, 'disabled_at', wire.dateTime),
      failing_since: wire.fieldOrNull(map, 'failing_since', wire.dateTime),
      etag: wire.field(map, 'etag', wire.string),
      created_by: wire.fieldOrNull(map, 'created_by', RelationToUser.fromJson),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      updated_at: wire.field(map, 'updated_at', wire.dateTime),
      secret: wire.field(map, 'secret', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'organization_id': organization_id,
    'url': url,
    'description': description,
    'enabled_events': enabled_events,
    'status': status,
    'disabled_reason': disabled_reason,
    'disabled_at': wire.orNull(disabled_at, wire.writeDateTime),
    'failing_since': wire.orNull(failing_since, wire.writeDateTime),
    'etag': etag,
    'created_by': created_by?.toJson(),
    'created_at': wire.writeDateTime(created_at),
    'updated_at': wire.writeDateTime(updated_at),
    'secret': secret,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEndpointWithSecret &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.url == url &&
          other.description == description &&
          wire.same(other.enabled_events, enabled_events) &&
          other.status == status &&
          other.disabled_reason == disabled_reason &&
          other.disabled_at == disabled_at &&
          other.failing_since == failing_since &&
          other.etag == etag &&
          other.created_by == created_by &&
          other.created_at == created_at &&
          other.updated_at == updated_at &&
          other.secret == secret);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    url,
    description,
    wire.hashOf(enabled_events),
    status,
    disabled_reason,
    disabled_at,
    failing_since,
    etag,
    created_by,
    created_at,
    updated_at,
    secret,
  ]);
}
