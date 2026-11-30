// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `itinerary.segment.created`: A segment was added to an itinerary.
///
/// A segment was appended or inserted, or made by a split as its second half.
///
/// `data.object` is an `ItinerarySegmentEventObject`.
///
/// Recorded by:
/// - `itinerary.segment.create`, triggered by `postItinerarySegment`. Always.
///   The new segment starts where the last one ends, which is not changed.
/// - `itinerary.segment.insert`, triggered by `postItinerarySegment`. Always.
/// - `itinerary.segment.split`, triggered by `postItinerarySegmentSplit`.
///   Always, for the second half.
final class ItinerarySegmentCreatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentCreatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItinerarySegmentEventObject`.
  final WebhookEventPayloadData<
    admin_schema.ItinerarySegmentEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItinerarySegmentEventObject`.
  static ItinerarySegmentCreatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentEventObject) {
      return null;
    }
    return ItinerarySegmentCreatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
