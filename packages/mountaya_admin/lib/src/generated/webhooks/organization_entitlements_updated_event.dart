// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import '../../../admin_schema.dart' as admin_schema;
import 'organization_entitlements_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.entitlements.updated`: What an organization holds changed.
///
/// The capabilities or studio features an organization holds changed: its
/// agreement with Mountaya changed, or its Data API subscription started or
/// ended, whoever made the change that started or ended it and whenever
/// Mountaya recorded it.
///
/// `data.object` is an `OrganizationEntitlementsEventObject`.
/// `data.previous_attributes` carries the former value of each of
/// `capabilities` and `studio_entitlements` that changed.
///
/// Recorded by:
/// - `organization.entitlements.update`, triggered by Mountaya's staff, the
///   payment provider's report, a daily or weekly check, or a member's change
///   to the organization's billing. When what the organization holds changes. A
///   recomputation that finds it unchanged records nothing.
final class OrganizationEntitlementsUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationEntitlementsUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, an
  /// `OrganizationEntitlementsEventObject`, and the former value of each field
  /// its change moved.
  final WebhookEventPayloadData<
    admin_schema.OrganizationEntitlementsEventObject,
    OrganizationEntitlementsUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `OrganizationEntitlementsEventObject`. It throws a `FormatException`
  /// where its previous attributes do not read.
  static OrganizationEntitlementsUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.OrganizationEntitlementsEventObject) {
      return null;
    }
    return OrganizationEntitlementsUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationEntitlementsUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
