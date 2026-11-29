// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'invoice_status.dart';
import 'webhook_event_object.dart';

/// An invoice as a webhook event carries it: its identifier, its status and its
/// amounts. The links to the invoice's page and document are never carried:
/// `getOrganizationBillingInvoices` lists them.
///
/// Every string it carries is bounded, and it carries no geometry, no file and
/// no credential, so a payload stays small whatever the resource holds.
final class InvoiceEventObject implements WebhookEventObject {
  /// Creates an `InvoiceEventObject` from the properties it is given.
  const InvoiceEventObject({
    required this.id,
    required this.organization_id,
    required this.status,
    required this.total,
    required this.amount_due,
    required this.currency,
    required this.created_at,
  });

  /// The kind of object this is, always `organization.billing.invoice`: the
  /// family of the event types that carry it, and what tells the members of
  /// `WebhookEventObject` apart.
  ///
  /// It is always `organization.billing.invoice`, the value naming this member
  /// of its union, which the type writes itself.
  core.String get object => 'organization.billing.invoice';

  /// Identifier of the invoice, as the payment provider issues it. It is not a
  /// UUID.
  final core.String id;

  /// Identifier of the organization the invoice is addressed to.
  final core.String organization_id;

  /// The invoice's status once this change was made.
  final InvoiceStatus status;

  /// The invoice's total, in the currency's minor unit.
  final core.int total;

  /// What is left to pay, in the currency's minor unit.
  final core.int amount_due;

  /// The invoice's currency, a lowercase ISO 4217 code.
  final core.String currency;

  /// When the invoice was raised.
  final core.DateTime created_at;

  /// Reads an `InvoiceEventObject` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static InvoiceEventObject fromJson(core.Object? json) {
    final map = wire.object(json);
    return InvoiceEventObject(
      id: wire.field(map, 'id', wire.string),
      organization_id: wire.field(map, 'organization_id', wire.string),
      status: wire.field(map, 'status', InvoiceStatus.fromJson),
      total: wire.field(map, 'total', wire.integer),
      amount_due: wire.field(map, 'amount_due', wire.integer),
      currency: wire.field(map, 'currency', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
    );
  }

  /// The JSON object the contract describes.
  @core.override
  core.Map<core.String, core.Object?> toJson() => {
    'object': object,
    'id': id,
    'organization_id': organization_id,
    'status': status,
    'total': total,
    'amount_due': amount_due,
    'currency': currency,
    'created_at': wire.writeDateTime(created_at),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is InvoiceEventObject &&
          other.id == id &&
          other.organization_id == organization_id &&
          other.status == status &&
          other.total == total &&
          other.amount_due == amount_due &&
          other.currency == currency &&
          other.created_at == created_at);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    organization_id,
    status,
    total,
    amount_due,
    currency,
    created_at,
  ]);
}
