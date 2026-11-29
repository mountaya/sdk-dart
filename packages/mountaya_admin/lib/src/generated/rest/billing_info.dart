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

import 'address.dart';
import 'tax_id.dart';

/// The billing information held for an organization: the name and email an
/// invoice is addressed to, the billing address, and the tax identifier when
/// one is registered. The address is absent when none is on file, and so is the
/// tax identifier.
final class BillingInfo {
  /// Creates a `BillingInfo` from the properties it is given.
  const BillingInfo({
    required this.name,
    required this.email,
    this.address,
    this.tax_id,
  });

  /// The name an invoice is addressed to. It starts as the organization's own
  /// name and is changed through the billing information update. Never empty:
  /// an update that sends an empty name restores the organization's own rather
  /// than clearing this. The ceiling is the update's hundred characters rather
  /// than the thirty an organization name is held to, because a payer is a
  /// legal entity and the two are not the same field.
  final core.String name;

  /// The address invoices and payment notices are sent to. It starts as the
  /// email address of the member who opened billing, which on this API is the
  /// user the session token names on `postOrganizationBillingProvision`, and is
  /// changed through the billing information update.
  final core.String email;

  /// The billing address. Absent when none is on file. While none is, saving a
  /// card fills it from the card's billing address, when the card carries one.
  final Address? address;

  /// The tax identifier registered against the account, such as an EU VAT
  /// number. Absent when none is registered.
  final TaxId? tax_id;

  /// Reads a `BillingInfo` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static BillingInfo fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingInfo(
      name: wire.field(map, 'name', wire.string),
      email: wire.field(map, 'email', wire.string),
      address: wire.fieldOrNull(map, 'address', Address.fromJson),
      tax_id: wire.fieldOrNull(map, 'tax_id', TaxId.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'email': email,
    'address': ?address?.toJson(),
    'tax_id': ?tax_id?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingInfo &&
          other.name == name &&
          other.email == email &&
          other.address == address &&
          other.tax_id == tax_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([name, email, address, tax_id]);
}
