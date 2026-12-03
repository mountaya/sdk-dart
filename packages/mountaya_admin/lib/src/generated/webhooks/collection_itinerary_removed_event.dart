// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `collection.itinerary.removed`: An itinerary left a collection.
///
/// An itinerary left a collection: it was removed from it, or the itinerary was
/// deleted.
///
/// `data.object` is an `CollectionItineraryEventObject`.
///
/// Recorded by:
/// - `itinerary.delete`, triggered by `deleteItinerary`. Once for each
///   collection that held the itinerary.
/// - `collection.itinerary.remove`, triggered by `deleteCollectionItinerary`.
///   When the collection held the itinerary.
final class CollectionItineraryRemovedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionItineraryRemovedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `CollectionItineraryEventObject`.
  final WebhookEventPayloadData<
    admin_schema.CollectionItineraryEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionItineraryEventObject`.
  static CollectionItineraryRemovedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionItineraryEventObject) {
      return null;
    }
    return CollectionItineraryRemovedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
