// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'collection_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `collection.updated`: A collection's name, description or privacy changed.
///
/// A collection's own fields were changed.
///
/// `data.object` is an `CollectionEventObject`. `data.previous_attributes`
/// carries the former value of each of `name`, `description` and `is_private`
/// that changed.
///
/// Recorded by:
/// - `collection.update`, triggered by `patchCollection`. When a field changes.
///   A request sending the values the collection already holds writes nothing
///   and records nothing.
final class CollectionUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionUpdatedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, a
  /// `CollectionEventObject`, and the former value of each field its change
  /// moved.
  final WebhookEventPayloadData<
    admin_schema.CollectionEventObject,
    CollectionUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionEventObject`. It throws a `FormatException` where its
  /// previous attributes do not read.
  static CollectionUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionEventObject) {
      return null;
    }
    return CollectionUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          CollectionUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
