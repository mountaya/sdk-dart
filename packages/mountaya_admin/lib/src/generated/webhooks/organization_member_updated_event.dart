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
import 'organization_member_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.member.updated`: A member's role changed.
///
/// A member's role changed: through `patchOrganizationMember`, or when
/// ownership was handed on, which records one for each of the two members.
///
/// `data.object` is an `OrganizationMemberEventObject`.
/// `data.previous_attributes` carries the former `role`.
///
/// Recorded by:
/// - `organization.ownership.transfer`, triggered by a change made in
///   Mountaya's web application. Twice: for the member who becomes owner, and
///   for the former owner, who becomes an admin.
/// - `organization.member.update`, triggered by `patchOrganizationMember` or a
///   change made in Mountaya's web application. When the role changes. A
///   request naming the role the member holds records nothing.
final class OrganizationMemberUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationMemberUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `OrganizationMemberEventObject`, and the former value of each field its
  /// change moved.
  final WebhookEventPayloadData<
    admin_schema.OrganizationMemberEventObject,
    OrganizationMemberUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `OrganizationMemberEventObject`. It throws a `FormatException` where
  /// its previous attributes do not read.
  static OrganizationMemberUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationMemberEventObject) {
      return null;
    }
    return OrganizationMemberUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationMemberUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
