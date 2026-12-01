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

/// `itinerary.deleted`: An itinerary was deleted.
///
/// An itinerary was deleted, with its segments, segment groups, waypoints,
/// publication and share link, which record no event of their own.
///
/// `data.object` is an `ItineraryEventObject`: the itinerary as it was, its
/// `status` and every other member, at the `version` one past the last it held,
/// since a delete is its last version change. Each collection that held it
/// records `collection.itinerary.removed` beside it.
///
/// Recorded by:
/// - `itinerary.delete`, triggered by `deleteItinerary`. Always.
final class ItineraryDeletedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItineraryDeletedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, an
  /// `ItineraryEventObject`.
  final WebhookEventPayloadData<admin_schema.ItineraryEventObject, core.Never>
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItineraryEventObject`.
  static ItineraryDeletedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItineraryEventObject) {
      return null;
    }
    return ItineraryDeletedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
