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

/// `organization.publishable_key.revoked`: A publishable key was revoked.
///
/// A publishable key was revoked.
///
/// `data.object` is an `PublishableKeyEventObject`.
///
/// Recorded by:
/// - `organization.publishable_key.revoke`, triggered by
///   `deleteOrganizationPublishableKey`. When the key was in force. Revoking a
///   revoked key records nothing.
final class OrganizationPublishableKeyRevokedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationPublishableKeyRevokedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `PublishableKeyEventObject`.
  final WebhookEventPayloadData<
    admin_schema.PublishableKeyEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `PublishableKeyEventObject`.
  static OrganizationPublishableKeyRevokedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.PublishableKeyEventObject) {
      return null;
    }
    return OrganizationPublishableKeyRevokedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
