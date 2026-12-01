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

/// `organization.invitation.accepted`: An invitation was accepted.
///
/// The person invited accepted the invitation, and is a member from then on.
///
/// `data.object` is an `OrganizationInvitationEventObject`. The membership it
/// opened is recorded beside it as `organization.member.created`.
///
/// Recorded by:
/// - `organization.invitation.accept`, triggered by `postMyInvitationAccept` or
///   a change made in Mountaya's web application. Always.
final class OrganizationInvitationAcceptedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationInvitationAcceptedEvent({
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
  static OrganizationInvitationAcceptedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationInvitationEventObject) {
      return null;
    }
    return OrganizationInvitationAcceptedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
