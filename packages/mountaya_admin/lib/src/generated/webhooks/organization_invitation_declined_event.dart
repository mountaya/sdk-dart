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

/// `organization.invitation.declined`: An invitation was declined.
///
/// The person invited declined the invitation.
///
/// `data.object` is an `OrganizationInvitationEventObject`. Its `actor` is the
/// person invited, a `user` with no `user_id`: the invitation names them by the
/// address it was sent to, and declining it tells the organization nothing of
/// the account that did.
///
/// Recorded by:
/// - `organization.invitation.decline`, triggered by `deleteMyInvitation` or a
///   change made in Mountaya's web application. When the invitation was waiting
///   for the person.
final class OrganizationInvitationDeclinedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationInvitationDeclinedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `OrganizationInvitationEventObject`.
  final WebhookEventPayloadData<
    admin_schema.OrganizationInvitationEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `OrganizationInvitationEventObject`.
  static OrganizationInvitationDeclinedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationInvitationEventObject) {
      return null;
    }
    return OrganizationInvitationDeclinedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
