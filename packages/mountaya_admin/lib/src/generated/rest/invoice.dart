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

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;
import 'package:mountaya_client/src/transport/contracts/url.dart' as rfc3986;

import 'invoice_status.dart';

/// An invoice on the organization's billing account, open or already settled.
/// Amounts are in the currency's minor unit, for example cents. The two links
/// are where the payer views and downloads the document, and neither is present
/// while an invoice is still a draft. An organization billed by its agreement
/// with Mountaya, or awaiting one, is given the PDF alone.
final class Invoice {
  /// Creates an `Invoice` from the properties it is given.
  const Invoice({
    required this.id,
    this.number,
    required this.created_at,
    required this.total,
    required this.amount_due,
    required this.currency,
    required this.status,
    this.hosted_invoice_url,
    this.invoice_pdf,
  });

  /// Identifier of the invoice. Opaque, and issued by the payment provider
  /// rather than by Mountaya, so do not parse it as a UUID the way every `id`
  /// Mountaya issues can be.
  final core.String id;

  /// The invoice number a payer quotes, for example `MTYA-0042`. Absent while
  /// the invoice is a draft and has not been numbered.
  final core.String? number;

  /// When the invoice was raised.
  final core.DateTime created_at;

  /// The invoice total, in the currency's minor unit.
  final core.int total;

  /// What is still owed, in the currency's minor unit: zero once the invoice is
  /// paid, and on a void invoice, which nobody owes. An uncollectible invoice
  /// keeps what was left unpaid, and a draft carries what it will ask for once
  /// finalized.
  final core.int amount_due;

  /// The three-letter ISO 4217 code the invoice is denominated in, for example
  /// `eur`.
  final core.String currency;

  /// Where the invoice stands in its lifecycle.
  final InvoiceStatus status;

  /// A link the payer follows to view and settle the invoice online. Absent
  /// while the invoice is a draft, and on every invoice of an organization
  /// billed by its agreement with Mountaya, or awaiting one, which settles its
  /// invoices as the agreement says rather than online.
  final rfc3986.Url? hosted_invoice_url;

  /// A link to the invoice as a PDF. Absent while the invoice is a draft.
  final rfc3986.Url? invoice_pdf;

  /// Reads an `Invoice` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Invoice fromJson(core.Object? json) {
    final map = wire.object(json);
    return Invoice(
      id: wire.field(map, 'id', wire.string),
      number: wire.fieldOrNull(map, 'number', wire.string),
      created_at: wire.field(map, 'created_at', wire.dateTime),
      total: wire.field(map, 'total', wire.integer),
      amount_due: wire.field(map, 'amount_due', wire.integer),
      currency: wire.field(map, 'currency', wire.string),
      status: wire.field(map, 'status', InvoiceStatus.fromJson),
      hosted_invoice_url: wire.fieldOrNull(map, 'hosted_invoice_url', wire.url),
      invoice_pdf: wire.fieldOrNull(map, 'invoice_pdf', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'number': ?number,
    'created_at': wire.writeDateTime(created_at),
    'total': total,
    'amount_due': amount_due,
    'currency': currency,
    'status': status,
    'hosted_invoice_url': ?hosted_invoice_url,
    'invoice_pdf': ?invoice_pdf,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Invoice &&
          other.id == id &&
          other.number == number &&
          other.created_at == created_at &&
          other.total == total &&
          other.amount_due == amount_due &&
          other.currency == currency &&
          other.status == status &&
          other.hosted_invoice_url == hosted_invoice_url &&
          other.invoice_pdf == invoice_pdf);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    id,
    number,
    created_at,
    total,
    amount_due,
    currency,
    status,
    hosted_invoice_url,
    invoice_pdf,
  ]);
}
