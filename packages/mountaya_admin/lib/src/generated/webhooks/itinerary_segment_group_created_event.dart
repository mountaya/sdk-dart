// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `itinerary.segment_group.created`: A segment group was created.
///
/// A segment group was created.
///
/// `data.object` is an `ItinerarySegmentGroupEventObject`.
///
/// Recorded by:
/// - `itinerary.segment_group.create`, triggered by
///   `postItinerarySegmentGroup`. Always.
final class ItinerarySegmentGroupCreatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItinerarySegmentGroupCreatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItinerarySegmentGroupEventObject`.
  final WebhookEventPayloadData<
    admin_schema.ItinerarySegmentGroupEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItinerarySegmentGroupEventObject`.
  static ItinerarySegmentGroupCreatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItinerarySegmentGroupEventObject) {
      return null;
    }
    return ItinerarySegmentGroupCreatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
