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
import 'package:mountaya_client/src/transport/contracts/operation_caller.dart' as transport;

import 'webhook_delivery_outcome.dart';
import 'webhook_event_actor_type.dart';
import 'webhook_event_type.dart';

/// The query of `getOrganizationWebhookEvents`, one property to a parameter.
final class GetOrganizationWebhookEventsQuery
    implements transport.PagedQuery<GetOrganizationWebhookEventsQuery> {
  /// Creates the query from the parameters it is given.
  const GetOrganizationWebhookEventsQuery({
    this.cursor,
    this.limit,
    this.type,
    this.family,
    this.related_object_id,
    this.request_id,
    this.actor_type,
    this.actor_user_id,
    this.delivery_outcome,
    this.start_at,
    this.end_at,
  });

  /// Where the page starts: the `next_cursor` the previous page reported at
  /// `extensions.metadata.pagination`, sent back unchanged. Omitted, the
  /// listing starts at its first item.
  ///
  /// A cursor is opaque: it is not an offset and not an identifier, and a
  /// client never builds or edits one, and it is never longer than 1024
  /// characters. It is bound to the operation that issued it, to its filters
  /// and its `sort`, and to the scope it listed, such as the organization or
  /// the collection in the path or the key's own organization. On
  /// `getItineraries`, `getZones` and `getCollections`, whose scope
  /// `organization_id` may leave implicit, it is bound as well to the tier of
  /// the credential it was issued to, a key alone (or with a session token
  /// minted without `user_id`, which reads as one) or a key with a session
  /// token naming a member. The next page is asked for the same way. A cursor
  /// sent to another operation, with different filters, a different `sort`,
  /// another scope or, on those three, another tier of credential, or altered
  /// in any way, is a `400` at `["request", "query", "cursor"]`. On every
  /// listing, each page applies the read tier of the credential that asks for
  /// it. Paging is by position in the sort order rather than by count, so an
  /// item whose sort key does not change is never skipped or served twice,
  /// whatever is created or deleted between two pages.
  @core.override
  final core.String? cursor;

  /// How many items one page holds, between 1 and 100; 50 when omitted, on
  /// every listing that pages. `extensions.metadata.pagination.limit` reports
  /// the size the page was served at. A page shorter than `limit` is not how
  /// the end is told: the end is a `next_cursor` of `null`. The page is cut
  /// after authorization, so it never widens what a caller can read.
  ///
  /// Left out, the server applies the default the contract states.
  @core.override
  final core.int? limit;

  /// Keep only the events of this type.
  final WebhookEventType? type;

  /// Keep only the events of this family, every type of it:
  /// `organization.member` keeps `organization.member.created`, `.updated` and
  /// `.deleted`. A family the contract does not publish is a `400`.
  final core.String? family;

  /// Keep only the events about this object, the `related_object.id` they
  /// carry: a UUID, or an invoice's or a payment method's identifier.
  final core.String? related_object_id;

  /// Keep only the events this API request recorded: the `X-Request-Id` its
  /// answer carried, 32 lowercase hexadecimal characters.
  final core.String? request_id;

  /// Keep only the events this kind of actor made. `user` includes what
  /// Mountaya's support made as a person, at their request.
  final WebhookEventActorType? actor_type;

  /// Keep only the events this person made, or Mountaya's support made as this
  /// person, at their request.
  final core.String? actor_user_id;

  /// Keep only the events with at least one delivery standing so: `exhausted`
  /// lists what an endpoint never received.
  final WebhookDeliveryOutcome? delivery_outcome;

  /// The first instant covered, inclusive, as an RFC 3339 date-time. Events and
  /// deliveries are kept 13 months, so an instant before that covers nothing
  /// more. A `start_at` after `end_at` is a `400` naming both.
  final core.DateTime? start_at;

  /// The instant the range ends at, exclusive, as an RFC 3339 date-time.
  /// Omitted, the range runs to the moment the request is answered.
  final core.DateTime? end_at;

  /// This query with its `cursor` and `limit` replaced, every other parameter
  /// as it is, which is how a walk asks for each page.
  @core.override
  GetOrganizationWebhookEventsQuery withPage({
    required core.String? cursor,
    required core.int limit,
  }) => GetOrganizationWebhookEventsQuery(
    cursor: cursor,
    limit: limit,
    type: type,
    family: family,
    related_object_id: related_object_id,
    request_id: request_id,
    actor_type: actor_type,
    actor_user_id: actor_user_id,
    delivery_outcome: delivery_outcome,
    start_at: start_at,
    end_at: end_at,
  );

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'cursor': ?cursor,
    'limit': ?limit,
    'type': ?type,
    'family': ?family,
    'related_object_id': ?related_object_id,
    'request_id': ?request_id,
    'actor_type': ?actor_type,
    'actor_user_id': ?actor_user_id,
    'delivery_outcome': ?delivery_outcome,
    'start_at': ?wire.orNull(start_at, wire.writeDateTime),
    'end_at': ?wire.orNull(end_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationWebhookEventsQuery &&
          other.cursor == cursor &&
          other.limit == limit &&
          other.type == type &&
          other.family == family &&
          other.related_object_id == related_object_id &&
          other.request_id == request_id &&
          other.actor_type == actor_type &&
          other.actor_user_id == actor_user_id &&
          other.delivery_outcome == delivery_outcome &&
          other.start_at == start_at &&
          other.end_at == end_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    cursor,
    limit,
    type,
    family,
    related_object_id,
    request_id,
    actor_type,
    actor_user_id,
    delivery_outcome,
    start_at,
    end_at,
  ]);
}
