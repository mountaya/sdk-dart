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
import 'itinerary_segment_group_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `itinerary.segment_group.updated`: A segment group changed.
///
/// A segment group's name, colour, speed or segments changed.
///
/// `data.object` is an `ItinerarySegmentGroupEventObject`.
/// `data.previous_attributes` carries the former value of each of `name` and
/// `color` that changed.
///
/// Recorded by:
/// - `itinerary.segment_group.update`, triggered by
///   `patchItinerarySegmentGroup`. When the group keeps at least two segments:
///   every accepted change writes a new revision of it, one that sends the
///   values already held included.
final class ItinerarySegmentGroupUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentGroupUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItinerarySegmentGroupEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.ItinerarySegmentGroupEventObject,
    ItinerarySegmentGroupUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItinerarySegmentGroupEventObject`. It throws a `FormatException`
  /// where its previous attributes do not read.
  static ItinerarySegmentGroupUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentGroupEventObject) {
      return null;
    }
    return ItinerarySegmentGroupUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          ItinerarySegmentGroupUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
