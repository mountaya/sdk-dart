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

/// `collection.deleted`: A collection was deleted.
///
/// A collection was deleted. What it held and its share link go with it, and
/// record no event of their own.
///
/// `data.object` is an `CollectionEventObject`: the collection as it was, at
/// the `version` one past the last it held, since a delete is its last version
/// change.
///
/// Recorded by:
/// - `collection.delete`, triggered by `deleteCollection`. Always. The
///   itineraries and zones it held are not changed, and leave it without an
///   event of their own.
final class CollectionDeletedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionDeletedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, a
  /// `CollectionEventObject`.
  final WebhookEventPayloadData<admin_schema.CollectionEventObject, core.Never>
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionEventObject`.
  static CollectionDeletedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionEventObject) {
      return null;
    }
    return CollectionDeletedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
