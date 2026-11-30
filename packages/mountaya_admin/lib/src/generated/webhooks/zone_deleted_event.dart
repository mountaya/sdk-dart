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

/// `zone.deleted`: A zone was deleted.
///
/// A zone was deleted, with its publication, which records no event of its own.
///
/// `data.object` is an `ZoneEventObject`: the zone as it was, its `status` and
/// every other member, at the `version` one past the last it held, since a
/// delete is its last version change. Each collection that held it records
/// `collection.zone.removed` beside it.
///
/// Recorded by:
/// - `zone.delete`, triggered by `deleteZone`. Always.
final class ZoneDeletedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ZoneDeletedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, a `ZoneEventObject`.
  final WebhookEventPayloadData<admin_schema.ZoneEventObject, core.Never> data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ZoneEventObject`.
  static ZoneDeletedEvent? fromEnvelope(admin_schema.WebhookEvent envelope) {
    final object = envelope.data.object;
    if (object is! admin_schema.ZoneEventObject) {
      return null;
    }
    return ZoneDeletedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
