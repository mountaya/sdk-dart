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

import 'webhook_event_actor.dart';
import 'webhook_event_data.dart';
import 'webhook_event_related_object.dart';
import 'webhook_event_request.dart';
import 'webhook_event_type.dart';

/// A webhook event: a change Mountaya recorded, as it is delivered to an
/// endpoint and listed by `getOrganizationWebhookEvents`. The body of a
/// delivery is exactly this object, and its signature covers those bytes. Every
/// public type and the lean object it carries is an entry of this document's
/// `webhooks`.
final class WebhookEvent {
  /// Creates a `WebhookEvent` from the properties it is given.
  const WebhookEvent({
    required this.id,
    required this.type,
    required this.api_version,
    required this.created_at,
    required this.organization_id,
    required this.task,
    required this.related_object,
    required this.data,
    required this.request,
    required this.actor,
  });

  /// Identifier of the event. Its leading bits are the moment it was recorded,
  /// so identifiers sort by time. A delivery can arrive more than once, so a
  /// receiver deduplicates on it.
  final core.String id;

  /// Always `webhook_event`.
  ///
  /// It is always `webhook_event`, which the type writes itself.
  core.String get object => 'webhook_event';

  /// What happened. The family before its last dot names the kind of
  /// `data.object`.
  final WebhookEventType type;

  /// The contract version the payload follows: the `info.version` of the
  /// document that describes it.
  final core.String api_version;

  /// When the change was made.
  final core.DateTime created_at;

  /// Identifier of the organization the change was made in.
  final core.String organization_id;

  /// The task that recorded the event: the resource's path and what was done,
  /// such as `organization.member.update`. The contract's `tasks.yaml` lists
  /// every task with what triggers it and the event types it records.
  final core.String task;

  /// The object the event is about.
  final WebhookEventRelatedObject related_object;

  /// The object, and what the change moved.
  final WebhookEventData data;

  /// The request that made the change, a change made signed in to Mountaya's
  /// web application or by Mountaya's staff included. Null only when Mountaya
  /// made the change on its own: a schedule, work finished after a request was
  /// answered, or the payment provider's report.
  final WebhookEventRequest? request;

  /// Who made the change.
  final WebhookEventActor actor;

  /// Reads a `WebhookEvent` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WebhookEvent fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookEvent(
      id: wire.field(map, 'id', wire.string),
      type: wire.field(map, 'type', WebhookEventType.fromJson),
      api_version: wire.field(map, 'api_version', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      organization_id: wire.field(map, 'organization_id', wire.string),
      task: wire.field(map, 'task', wire.string),
      related_object: wire.field(
        map,
        'related_object',
        WebhookEventRelatedObject.fromJson,
      ),
      data: wire.field(map, 'data', WebhookEventData.fromJson),
      request: wire.fieldOrNull(map, 'request', WebhookEventRequest.fromJson),
      actor: wire.field(map, 'actor', WebhookEventActor.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'object': object,
    'type': type,
    'api_version': api_version,
    'created_at': wire.writeDateTime(created_at),
    'organization_id': organization_id,
    'task': task,
    'related_object': related_object.toJson(),
    'data': data.toJson(),
    'request': request?.toJson(),
    'actor': actor.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookEvent &&
          other.id == id &&
          other.type == type &&
          other.api_version == api_version &&
          other.created_at == created_at &&
          other.organization_id == organization_id &&
          other.task == task &&
          other.related_object == related_object &&
          other.data == data &&
          other.request == request &&
          other.actor == actor);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    type,
    api_version,
    created_at,
    organization_id,
    task,
    related_object,
    data,
    request,
    actor,
  ]);
}
