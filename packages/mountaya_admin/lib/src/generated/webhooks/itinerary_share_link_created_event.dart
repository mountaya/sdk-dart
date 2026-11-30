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

/// `itinerary.share_link.created`: An itinerary's share link was created.
///
/// An itinerary's share link was minted, the first time it was asked for.
///
/// `data.object` is an `ItineraryShareLinkEventObject`.
///
/// Recorded by:
/// - `itinerary.share_link.create`, triggered by `postItineraryShareLink`. When
///   the link is minted. Returning the link the itinerary already has records
///   nothing.
final class ItineraryShareLinkCreatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItineraryShareLinkCreatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `ItineraryShareLinkEventObject`.
  final WebhookEventPayloadData<
    admin_schema.ItineraryShareLinkEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItineraryShareLinkEventObject`.
  static ItineraryShareLinkCreatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItineraryShareLinkEventObject) {
      return null;
    }
    return ItineraryShareLinkCreatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
