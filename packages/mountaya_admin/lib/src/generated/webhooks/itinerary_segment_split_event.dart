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

/// `itinerary.segment.split`: A segment was cut in two.
///
/// A segment was cut in two and is now the first half. The second half records
/// `itinerary.segment.created`.
///
/// `data.object` is an `ItinerarySegmentEventObject`.
///
/// Recorded by:
/// - `itinerary.segment.split`, triggered by `postItinerarySegmentSplit`.
///   Always, for the segment cut, which is the first half.
final class ItinerarySegmentSplitEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentSplitEvent({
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
  static ItinerarySegmentSplitEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentEventObject) {
      return null;
    }
    return ItinerarySegmentSplitEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
