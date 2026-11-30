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

/// `organization.billing.info.updated`: An organization's billing information
/// changed.
///
/// What the organization's invoices are addressed to was written.
///
/// `data.object` is an `BillingInfoEventObject`.
///
/// Recorded by:
/// - `organization.billing.info.update`, triggered by
///   `patchOrganizationBillingInfo`. When the request names at least one part
///   of the billing information, each named in `fields`. A request naming none
///   writes nothing and records nothing.
/// - `organization.billing.payment_method.attach`, triggered by
///   `postOrganizationBillingPaymentMethod`. When the organization's billing
///   information held no address and the payment method's is copied to it, with
///   `fields` naming `address`.
final class OrganizationBillingInfoUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationBillingInfoUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `BillingInfoEventObject`.
  final WebhookEventPayloadData<admin_schema.BillingInfoEventObject, core.Never>
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `BillingInfoEventObject`.
  static OrganizationBillingInfoUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.BillingInfoEventObject) {
      return null;
    }
    return OrganizationBillingInfoUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
