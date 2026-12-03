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
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';
import 'zone_updated_previous_attributes.dart';

/// `zone.updated`: A zone changed.
///
/// A zone was changed: its fields, its area or its validity window.
///
/// `data.object` is an `ZoneEventObject`. `data.previous_attributes` carries
/// the former value of each of `name`, `description`, `level`, `mode`,
/// `is_private`, `start_at` and `end_at` that changed.
///
/// Recorded by:
/// - `zone.update`, triggered by `patchZone`. Always: every accepted change
///   writes a new revision, one that sends the values already held included.
final class ZoneUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const ZoneUpdatedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, a `ZoneEventObject`, and
  /// the former value of each field its change moved.
  final WebhookEventPayloadData<
    admin_schema.ZoneEventObject,
    ZoneUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `ZoneEventObject`. It throws a `FormatException` where its previous
  /// attributes do not read.
  static ZoneUpdatedEvent? fromEnvelope(admin_schema.WebhookEvent envelope) {
    final object = envelope.data.object;
    if (object is! admin_schema.ZoneEventObject) {
      return null;
    }
    return ZoneUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          ZoneUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
