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

/// Where an invoice stands. The order is the lifecycle: an invoice is drafted,
/// opened for payment, and then ends paid or void, or is left uncollectible and
/// still owed.
///
/// These five are the payment provider's own set, echoed rather than
/// translated. A client may switch on them, and should treat a value outside
/// them as unrecognized rather than as an error: it would mean the provider had
/// added a status, which is not something this contract gets to refuse on its
/// behalf.
///
/// `hosted_invoice_url` and `invoice_pdf` are absent while the status is
/// `draft` and carry a link from `open` onwards (`hosted_invoice_url` never
/// does for an organization billed by its agreement with Mountaya, or awaiting
/// one), so a client that renders a pay button reads this field and offers the
/// button only when `hosted_invoice_url` is present.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const InvoiceStatus(core.String value) implements core.String {
  /// A draft, not finalized: it cannot be paid, and no link to pay it exists.
  static const InvoiceStatus draft = InvoiceStatus('draft');

  /// Finalized and payable. This is the status a payer is asked to act on.
  static const InvoiceStatus open = InvoiceStatus('open');

  /// Settled in full. Terminal.
  static const InvoiceStatus paid = InvoiceStatus('paid');

  /// Canceled before it was paid, and owed by nobody. Terminal. An
  /// organization's invoice history never lists one.
  static const InvoiceStatus void_ = InvoiceStatus('void');

  /// Finalized and unpaid after every retry, and still owed: the organization's
  /// card is charged for it before another Data API subscription opens, and the
  /// open is refused with a `402` while it stays unpaid. Paying it moves it to
  /// `paid`.
  static const InvoiceStatus uncollectible = InvoiceStatus('uncollectible');

  /// Reads an `InvoiceStatus` from its wire value, which may be one this build
  /// has never seen.
  static InvoiceStatus fromJson(core.Object? json) =>
      InvoiceStatus(wire.string(json));
}
