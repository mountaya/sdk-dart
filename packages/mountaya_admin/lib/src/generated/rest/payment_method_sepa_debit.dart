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

/// The display details of a SEPA Direct Debit mandate. Only what a payer needs
/// to recognize which account it is: the last four characters of the IBAN, the
/// country the account is held in, and the bank and branch codes when they are
/// known. The IBAN itself is never carried by this contract.
final class PaymentMethodSepaDebit {
  /// Creates a `PaymentMethodSepaDebit` from the properties it is given.
  const PaymentMethodSepaDebit({
    required this.last4,
    required this.country,
    this.bank_code,
    this.branch_code,
  });

  /// The last four characters of the IBAN.
  final core.String last4;

  /// The two-letter ISO 3166-1 alpha-2 code of the country the account is held
  /// in. Always exactly two characters here, unlike the country on a billing
  /// address, which an update may send empty to clear.
  final core.String country;

  /// The code identifying the bank holding the account.
  final core.String? bank_code;

  /// The code identifying the branch holding the account.
  final core.String? branch_code;

  /// Reads a `PaymentMethodSepaDebit` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PaymentMethodSepaDebit fromJson(core.Object? json) {
    final map = wire.object(json);
    return PaymentMethodSepaDebit(
      last4: wire.field(map, 'last4', wire.string),
      country: wire.field(map, 'country', wire.string),
      bank_code: wire.fieldOrNull(map, 'bank_code', wire.string),
      branch_code: wire.fieldOrNull(map, 'branch_code', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'last4': last4,
    'country': country,
    'bank_code': ?bank_code,
    'branch_code': ?branch_code,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PaymentMethodSepaDebit &&
          other.last4 == last4 &&
          other.country == country &&
          other.bank_code == bank_code &&
          other.branch_code == branch_code);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([last4, country, bank_code, branch_code]);
}
