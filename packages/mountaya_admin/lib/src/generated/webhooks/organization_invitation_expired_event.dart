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

/// `organization.invitation.expired`: An invitation lapsed unanswered.
///
/// An invitation lapsed unanswered thirty days after it was made, and was
/// cleared away.
///
/// `data.object` is an `OrganizationInvitationEventObject`.
///
/// Recorded by:
/// - `organization.invitation.create`, triggered by
///   `postOrganizationInvitation` or a change made in Mountaya's web
///   application. Once for each invitation of the organization that had lapsed
///   unanswered, cleared before the new one is counted against the seats.
/// - `organization.invitation.revoke`, triggered by
///   `deleteOrganizationInvitation` or a change made in Mountaya's web
///   application. When the invitation had lapsed unanswered and had not been
///   cleared yet.
/// - `organization.invitation.expire`, triggered by a schedule that runs every
///   hour. Once for each invitation that lapsed since the last run.
final class OrganizationInvitationExpiredEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationInvitationExpiredEvent({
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
  static OrganizationInvitationExpiredEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationInvitationEventObject) {
      return null;
    }
    return OrganizationInvitationExpiredEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
