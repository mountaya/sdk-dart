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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'collection_itinerary_moved_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `collection.itinerary.moved`: An itinerary moved within a collection.
///
/// An itinerary moved to another position in a collection.
///
/// `data.object` is an `CollectionItineraryEventObject`.
/// `data.previous_attributes` carries the former `position`.
///
/// Recorded by:
/// - `collection.itinerary.move`, triggered by `patchCollectionItinerary`. When
///   the itinerary's position changes. A request naming the position it holds
///   records nothing.
final class CollectionItineraryMovedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionItineraryMovedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `CollectionItineraryEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.CollectionItineraryEventObject,
    CollectionItineraryMovedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionItineraryEventObject`. It throws a `FormatException`
  /// where its previous attributes do not read.
  static CollectionItineraryMovedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionItineraryEventObject) {
      return null;
    }
    return CollectionItineraryMovedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          CollectionItineraryMovedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
