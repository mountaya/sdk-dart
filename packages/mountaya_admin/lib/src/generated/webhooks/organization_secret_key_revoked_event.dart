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

/// `organization.secret_key.revoked`: A secret key was revoked.
///
/// A secret key was revoked, signed in to Mountaya's web application.
///
/// `data.object` is an `SecretKeyEventObject`.
///
/// Recorded by:
/// - `organization.secret_key.revoke`, triggered by a change made in Mountaya's
///   web application. When the key was in force.
final class OrganizationSecretKeyRevokedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationSecretKeyRevokedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `SecretKeyEventObject`.
  final WebhookEventPayloadData<admin_schema.SecretKeyEventObject, core.Never>
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `SecretKeyEventObject`.
  static OrganizationSecretKeyRevokedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.SecretKeyEventObject) {
      return null;
    }
    return OrganizationSecretKeyRevokedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
