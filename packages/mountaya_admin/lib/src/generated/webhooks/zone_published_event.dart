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

/// `zone.published`: A zone was published.
///
/// A zone was published: a first publication, or a republication replacing the
/// live one.
///
/// `data.object` is an `ZoneEventObject`.
///
/// Recorded by:
/// - `zone.publish`, triggered by `postZonePublication`. Always: a
///   republication replaces the live publication and is recorded too.
final class ZonePublishedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ZonePublishedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, a `ZoneEventObject`.
  final WebhookEventPayloadData<admin_schema.ZoneEventObject, core.Never> data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ZoneEventObject`.
  static ZonePublishedEvent? fromEnvelope(admin_schema.WebhookEvent envelope) {
    final object = envelope.data.object;
    if (object is! admin_schema.ZoneEventObject) {
      return null;
    }
    return ZonePublishedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
