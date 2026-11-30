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

/// The display details of a card. Only what a payer needs to recognize which
/// card it is: the brand, the last four digits and the expiry. The card number
/// itself is never carried by this contract.
final class PaymentMethodCard {
  /// Creates a `PaymentMethodCard` from the properties it is given.
  const PaymentMethodCard({
    required this.brand,
    required this.last4,
    required this.exp_month,
    required this.exp_year,
  });

  /// The card brand, for example `visa`, `mastercard` or `amex`.
  final core.String brand;

  /// The last four digits of the card number.
  final core.String last4;

  /// The expiry month, 1 through 12.
  final core.int exp_month;

  /// The expiry year, four digits.
  final core.int exp_year;

  /// Reads a `PaymentMethodCard` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static PaymentMethodCard fromJson(core.Object? json) {
    final map = wire.object(json);
    return PaymentMethodCard(
      brand: wire.field(map, 'brand', wire.string),
      last4: wire.field(map, 'last4', wire.string),
      exp_month: wire.field(map, 'exp_month', wire.integer),
      exp_year: wire.field(map, 'exp_year', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'brand': brand,
    'last4': last4,
    'exp_month': exp_month,
    'exp_year': exp_year,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PaymentMethodCard &&
          other.brand == brand &&
          other.last4 == last4 &&
          other.exp_month == exp_month &&
          other.exp_year == exp_year);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([brand, last4, exp_month, exp_year]);
}
