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

/// `organization.billing.payment_method.attached`: A payment method was saved.
///
/// A payment method was saved to the organization. It is recorded once for the
/// payment method, whatever became of the request that saved it: one saved and
/// not made the default, because the organization's Data API subscription could
/// not be opened on it, is recorded too.
///
/// `data.object` is an `PaymentMethodEventObject`.
///
/// Recorded by:
/// - `organization.billing.payment_method.attach`, triggered by
///   `postOrganizationBillingPaymentMethod`. Once for each payment method
///   saved, whether or not it becomes the one the organization is charged on:
///   `is_default` says whether it was when the event was recorded.
final class OrganizationBillingPaymentMethodAttachedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationBillingPaymentMethodAttachedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `PaymentMethodEventObject`.
  final WebhookEventPayloadData<
    admin_schema.PaymentMethodEventObject,
    core.Never
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `PaymentMethodEventObject`.
  static OrganizationBillingPaymentMethodAttachedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.PaymentMethodEventObject) {
      return null;
    }
    return OrganizationBillingPaymentMethodAttachedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(object: object),
    );
  }
}
