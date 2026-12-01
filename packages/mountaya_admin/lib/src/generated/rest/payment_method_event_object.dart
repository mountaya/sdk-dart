// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_event_object.dart';

/// A payment method as a webhook event carries it: its identifier and whether
/// it is the one the organization is charged on.
/// `getOrganizationBillingPaymentMethods` reads its details.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class PaymentMethodEventObject implements WebhookEventObject {
  /// Creates a `PaymentMethodEventObject` from the properties it is given.
  const PaymentMethodEventObject({
    required this.id,
    required this.organization_id,
    required this.is_default,
  });

  /// The kind of object this is, always `organization.billing.payment_method`:
  /// the family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.billing.payment_method`, the value naming this
  /// member of its union, which the type writes itself.
  core.String get object => 'organization.billing.payment_method';

  /// Identifier of the payment method, the payment provider's `pm_` identifier.
  /// It is not a UUID.
  final core.String id;

  /// Identifier of the organization the payment method belongs to.
  final core.String organization_id;

  /// Whether the organization is charged on it once this change was made.
  final core.bool is_default;

  /// Reads a `PaymentMethodEventObject` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PaymentMethodEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return PaymentMethodEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      is_default: wire.field(map, 'is_default', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'is_default': is_default,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PaymentMethodEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.is_default == is_default);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([id, organization_id, is_default]);
}
