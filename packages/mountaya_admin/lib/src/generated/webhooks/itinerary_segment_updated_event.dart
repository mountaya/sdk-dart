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

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'itinerary_segment_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `itinerary.segment.updated`: A segment changed.
///
/// A segment was changed, or re-routed to meet a neighbour whose shared point a
/// change moved.
///
/// `data.object` is an `ItinerarySegmentEventObject`.
/// `data.previous_attributes` carries the former `name`.
///
/// Recorded by:
/// - `itinerary.segment.insert`, triggered by `postItinerarySegment`. For each
///   neighbour re-routed to meet the new segment, at most two.
/// - `itinerary.segment.update`, triggered by `patchItinerarySegment`. Always
///   for the segment, whose every accepted change writes a new revision, one
///   that sends the values already held included, and for each neighbour
///   re-routed because a new geometry moved the point they share.
final class ItinerarySegmentUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItinerarySegmentEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.ItinerarySegmentEventObject,
    ItinerarySegmentUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItinerarySegmentEventObject`. It throws a `FormatException` where
  /// its previous attributes do not read.
  static ItinerarySegmentUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentEventObject) {
      return null;
    }
    return ItinerarySegmentUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          ItinerarySegmentUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
