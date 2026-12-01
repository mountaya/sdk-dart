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

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

import 'webhook_endpoint_status.dart';

/// The changes to make to a webhook endpoint. Every field is optional, and an
/// omitted one keeps its value.
final class WebhookEndpointUpdateParams {
  /// Creates a `WebhookEndpointUpdateParams` from the properties it is given.
  ///
  /// `description` is a setter, assigned in a cascade after the type is built.
  WebhookEndpointUpdateParams({this.url, this.enabled_events, this.status});

  /// The URL Mountaya delivers to from the next delivery on, held to the rules
  /// of a new endpoint's. A delivery still retrying is sent to it.
  final rfc3986.Url? url;

  /// What the endpoint is for, at most 100 characters, trimmed. `null` clears
  /// it.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  core.String? get description => _description?.value;

  /// Assigns `description`, `null` included, which is then sent.
  set description(core.String? value) =>
      _description = wire.Assigned<core.String?>(value);

  wire.Assigned<core.String?>? _description;

  /// The event types the endpoint is sent, replacing the list whole, as a new
  /// endpoint's. The list is read when an event is handed to its deliveries, a
  /// moment after it is recorded: an event recorded just before the change may
  /// be delivered by either list, and every later one by the new.
  final core.List<core.String>? enabled_events;

  /// `disabled` stops every delivery to the endpoint, those still retrying
  /// included, with `disabled_reason` `requested`; `enabled` starts them again
  /// from the next event, and clears `failing_since`. The events recorded
  /// meanwhile are not sent on their own: `postOrganizationWebhookDelivery`
  /// redelivers them.
  final WebhookEndpointStatus? status;

  /// Reads a `WebhookEndpointUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static WebhookEndpointUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WebhookEndpointUpdateParams(
      url: wire.fieldOrNull(map, 'url', wire.url),
      enabled_events: wire.fieldOrNull(
        map,
        'enabled_events',
        wire.listOf(wire.string),
      ),
      status: wire.fieldOrNull(map, 'status', WebhookEndpointStatus.fromJson),
    );
    if (map.containsKey('description')) {
      result.description = wire.fieldOrNull(map, 'description', wire.string);
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'url': ?wire.orNull(url, wire.writeUrl),
    if (_description case final assigned?) 'description': assigned.value,
    'enabled_events': ?enabled_events,
    'status': ?status,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEndpointUpdateParams &&
          other.url == url &&
          other._description == _description &&
          wire.same(other.enabled_events, enabled_events) &&
          other.status == status);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    url,
    _description,
    wire.hashOf(enabled_events),
    status,
  ]);
}
