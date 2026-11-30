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
import 'organization_billing_payment_method_updated_previous_attributes.dart';
import 'webhook_event.dart';
import 'webhook_event_payload_data.dart';

/// `organization.billing.payment_method.updated`: A payment method became, or
/// stopped being, the default.
///
/// Which payment method the organization is charged on changed: one records it
/// for the new default and one for the former.
///
/// `data.object` is an `PaymentMethodEventObject`. `data.previous_attributes`
/// carries the former `is_default`.
///
/// Recorded by:
/// - `organization.billing.payment_method.attach`, triggered by
///   `postOrganizationBillingPaymentMethod`. When the payment method saved
///   becomes the one the organization is charged on: once for it and once for
///   the former default.
/// - `organization.billing.payment_method.set_default`, triggered by
///   `postOrganizationBillingPaymentMethodSetDefault`. When the default
///   changes: once for the new default and once for the former one.
final class OrganizationBillingPaymentMethodUpdatedEvent extends WebhookEvent {
  /// An event of [envelope], carrying [data].
  const OrganizationBillingPaymentMethodUpdatedEvent({
    required super.envelope,
    required this.data,
  });

  /// What the event says about its object: the object, a
  /// `PaymentMethodEventObject`, and the former value of each field its change
  /// moved.
  final WebhookEventPayloadData<
    admin_schema.PaymentMethodEventObject,
    OrganizationBillingPaymentMethodUpdatedPreviousAttributes
  >
  data;

  /// Reads the event from [envelope], or answers `null` where its `data.object`
  /// is no `PaymentMethodEventObject`. It throws a `FormatException` where its
  /// previous attributes do not read.
  static OrganizationBillingPaymentMethodUpdatedEvent? fromEnvelope(
    admin_schema.WebhookEvent envelope,
  ) {
    final object = envelope.data.object;
    if (object is! admin_schema.PaymentMethodEventObject) {
      return null;
    }
    return OrganizationBillingPaymentMethodUpdatedEvent(
      envelope: envelope,
      data: WebhookEventPayloadData(
        object: object,
        previous_attributes: wire.orNull(
          envelope.data.previous_attributes,
          OrganizationBillingPaymentMethodUpdatedPreviousAttributes.fromJson,
        ),
      ),
    );
  }
}
