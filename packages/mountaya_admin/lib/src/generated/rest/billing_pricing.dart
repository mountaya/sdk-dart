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

import 'billing_interval.dart';

/// What one price on a catalog product costs, for display. The catalog sells
/// one product, the Data API, on one metered monthly price: it is priced on
/// what is used, so it carries no flat amount and reads `unit_amount: null`
/// with `metered: true`. A price that is not metered would carry its flat
/// figure in `unit_amount` instead.
final class BillingPricing {
  /// Creates a `BillingPricing` from the properties it is given.
  const BillingPricing({
    required this.unit_amount,
    required this.currency,
    required this.interval,
    required this.metered,
  });

  /// The flat per-unit amount, in the currency's minor unit, so 15000 in EUR is
  /// 150.00 euros. Null for a metered price, which has no flat amount to show.
  final core.int? unit_amount;

  /// The lowercase ISO 4217 code the price bills in, for example `eur`.
  final core.String currency;

  /// How often the price recurs: `month` for the one price the catalog sells.
  final BillingInterval interval;

  /// Whether the price is billed on usage. A metered price has no
  /// `unit_amount`, so a reader shows it as metered rather than as a figure.
  final core.bool metered;

  /// Reads a `BillingPricing` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static BillingPricing fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingPricing(
      unit_amount: wire.fieldOrNull(map, 'unit_amount', wire.integer),
      currency: wire.field(map, 'currency', wire.string),
      interval: wire.field(map, 'interval', BillingInterval.fromJson),
      metered: wire.field(map, 'metered', wire.boolean),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'unit_amount': unit_amount,
    'currency': currency,
    'interval': interval,
    'metered': metered,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingPricing &&
          other.unit_amount == unit_amount &&
          other.currency == currency &&
          other.interval == interval &&
          other.metered == metered);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([unit_amount, currency, interval, metered]);
}
