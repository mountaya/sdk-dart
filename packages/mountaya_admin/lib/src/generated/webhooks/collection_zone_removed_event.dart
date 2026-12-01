// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `collection.zone.removed`: A zone left a collection.
///
/// A zone left a collection: it was removed from it, or the zone was deleted.
///
/// `data.object` is an `CollectionZoneEventObject`.
///
/// Recorded by:
/// - `zone.delete`, triggered by `deleteZone`. Once for each collection that
///   held the zone.
/// - `collection.zone.remove`, triggered by `deleteCollectionZone`. When the
///   collection held the zone.
final class CollectionZoneRemovedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionZoneRemovedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `CollectionZoneEventObject`.
  final WebhookEventPayloadData<
    admin_schema.CollectionZoneEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionZoneEventObject`.
  static CollectionZoneRemovedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionZoneEventObject) {
      return null;
    }
    return CollectionZoneRemovedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
