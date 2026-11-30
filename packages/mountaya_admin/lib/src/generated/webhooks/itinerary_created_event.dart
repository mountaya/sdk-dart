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

/// `itinerary.created`: An itinerary was created.
///
/// An itinerary was created, imported from a file or copied. `origin` says
/// which.
///
/// `data.object` is an `ItineraryEventObject`. The segments, segment groups and
/// waypoints it was made with are part of it, and record no event of their own.
///
/// Recorded by:
/// - `itinerary.create`, triggered by `postItinerary`. Always, with `origin`
///   `created`.
/// - `itinerary.import`, triggered by `postItineraryImport`. Always, with
///   `origin` `imported`. Its segments and waypoints are part of it, and record
///   no event of their own.
/// - `itinerary.duplicate`, triggered by `postItineraryDuplicate`. Always, for
///   the copy, with `origin` `duplicated`. The itinerary copied is not changed.
final class ItineraryCreatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ItineraryCreatedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, an
  /// `ItineraryEventObject`.
  final WebhookEventPayloadData<admin_schema.ItineraryEventObject, core.Never>
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ItineraryEventObject`.
  static ItineraryCreatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.ItineraryEventObject) {
      return null;
    }
    return ItineraryCreatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
