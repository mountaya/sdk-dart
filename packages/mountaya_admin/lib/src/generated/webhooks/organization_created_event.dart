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

/// `organization.created`: An organization was created.
///
/// An organization was created, with the user who created it as its owner.
///
/// `data.object` is an `OrganizationEventObject`. Its owner's membership is
/// recorded beside it as `organization.member.created`.
///
/// Recorded by:
/// - `organization.create`, triggered by `postOrganization` or a change made in
///   Mountaya's web application. Always.
final class OrganizationCreatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationCreatedEvent({required super.envelope, required this.data});

  /// What the event says about its object: the object, an
  /// `OrganizationEventObject`.
  final WebhookEventPayloadData<
    admin_schema.OrganizationEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `OrganizationEventObject`.
  static OrganizationCreatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationEventObject) {
      return null;
    }
    return OrganizationCreatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
