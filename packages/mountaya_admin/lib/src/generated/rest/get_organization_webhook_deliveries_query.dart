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
import 'webhook_destination_kind.dart';
import 'webhook_event_type.dart';
import 'webhook_failure_class.dart';
import 'webhook_failure_kind.dart';

/// The query of `getOrganizationWebhookDeliveries`, one property to a
/// parameter.
final class GetOrganizationWebhookDeliveriesQuery
    implements transport.PagedQuery<GetOrganizationWebhookDeliveriesQuery> {
  /// Creates the query from the parameters it is given.
  const GetOrganizationWebhookDeliveriesQuery({
    this.cursor,
    this.limit,
    this.webhook_endpoint_id,
    this.event_id,
    this.destination,
    this.outcome,
    this.failure_class,
    this.failure_kind,
    this.event_type,
    this.trigger_id,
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

  /// Keep only what concerns this webhook endpoint of the organization: one it
  /// holds, or one it deleted, whose deliveries stay readable for the 13 months
  /// they are kept. One that names no endpoint the organization held in those
  /// 13 months is a `400` naming it. Omitted, every destination is covered, the
  /// notification emails included.
  final core.String? webhook_endpoint_id;

  /// Keep only the deliveries of this event, by the `id`
  /// `getOrganizationWebhookEvents` lists: every one of them, where
  /// `getOrganizationWebhookEvent` carries the 100 most recently started.
  final core.String? event_id;

  /// Keep only the deliveries to this kind of destination: `email` keeps the
  /// notification emails.
  final WebhookDestinationKind? destination;

  /// Keep only the deliveries standing so.
  final WebhookDeliveryOutcome? outcome;

  /// Keep only the deliveries whose last attempt failed, and whose failure is
  /// this one's.
  final WebhookFailureClass? failure_class;

  /// Keep only the deliveries whose last attempt failed this way.
  final WebhookFailureKind? failure_kind;

  /// Keep only the deliveries of events of this type.
  final WebhookEventType? event_type;

  /// Keep only the deliveries one resend, test or redelivery started, by the
  /// `id` `postOrganizationWebhookDelivery` answered.
  final core.String? trigger_id;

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
  GetOrganizationWebhookDeliveriesQuery withPage({
    required core.String? cursor,
    required core.int limit,
  }) => GetOrganizationWebhookDeliveriesQuery(
    cursor: cursor,
    limit: limit,
    webhook_endpoint_id: webhook_endpoint_id,
    event_id: event_id,
    destination: destination,
    outcome: outcome,
    failure_class: failure_class,
    failure_kind: failure_kind,
    event_type: event_type,
    trigger_id: trigger_id,
    start_at: start_at,
    end_at: end_at,
  );

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'cursor': ?cursor,
    'limit': ?limit,
    'webhook_endpoint_id': ?webhook_endpoint_id,
    'event_id': ?event_id,
    'destination': ?destination,
    'outcome': ?outcome,
    'failure_class': ?failure_class,
    'failure_kind': ?failure_kind,
    'event_type': ?event_type,
    'trigger_id': ?trigger_id,
    'start_at': ?wire.orNull(start_at, wire.writeDateTime),
    'end_at': ?wire.orNull(end_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationWebhookDeliveriesQuery &&
          other.cursor == cursor &&
          other.limit == limit &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.event_id == event_id &&
          other.destination == destination &&
          other.outcome == outcome &&
          other.failure_class == failure_class &&
          other.failure_kind == failure_kind &&
          other.event_type == event_type &&
          other.trigger_id == trigger_id &&
          other.start_at == start_at &&
          other.end_at == end_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    cursor,
    limit,
    webhook_endpoint_id,
    event_id,
    destination,
    outcome,
    failure_class,
    failure_kind,
    event_type,
    trigger_id,
    start_at,
    end_at,
  ]);
}
