// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../../../admin_schema.dart' as admin_schema;
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `collection.share_link.rotated`: A collection's share link was rotated.
///
/// A collection's share link was given a new token, which disables the old one.
///
/// `data.object` is an `CollectionShareLinkEventObject`.
///
/// Recorded by:
/// - `collection.share_link.rotate`, triggered by
///   `postCollectionShareLinkRotate`. Always.
final class CollectionShareLinkRotatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const CollectionShareLinkRotatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `CollectionShareLinkEventObject`.
  final WebhookEventPayloadData<
    admin_schema.CollectionShareLinkEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `CollectionShareLinkEventObject`.
  static CollectionShareLinkRotatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.CollectionShareLinkEventObject) {
      return null;
    }
    return CollectionShareLinkRotatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
