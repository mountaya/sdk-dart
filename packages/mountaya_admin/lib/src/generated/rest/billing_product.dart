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

import 'billing_pricing.dart';
import 'billing_unit_kind.dart';
import 'capability.dart';

/// One entry in the billing catalog. There is one product per unit of access an
/// organization can buy, and each carries the capabilities it grants, how it is
/// quantified, and the price it is sold on. The Data API is the one product
/// sold this way. What an agreement with Mountaya grants is not in the catalog.
final class BillingProduct {
  /// Creates a `BillingProduct` from the properties it is given.
  const BillingProduct({
    required this.key,
    required this.label,
    required this.granted_capabilities,
    required this.unit_kind,
    required this.contact_sales_only,
    required this.prices,
  });

  /// Stable identifier of the product. It is what a client keys on; the label
  /// beside it is what a client shows.
  final core.String key;

  /// The product's name, as it reads to a buyer. Unbounded, unlike the labels a
  /// caller authors on a waypoint or an AI credential field, because a caller
  /// never writes it.
  final core.String label;

  /// The capabilities the organization holds once this product is bought.
  final core.List<Capability> granted_capabilities;

  /// How the product is counted.
  final BillingUnitKind unit_kind;

  /// Whether the product is agreed rather than bought: it is granted by the
  /// organization's agreement with Mountaya, and no card opens it.
  final core.bool contact_sales_only;

  /// The prices the product is sold on, one entry each. The Data API is sold on
  /// one metered price, billed by the month. A price whose display figure could
  /// not be resolved is left out rather than sent empty, so a product where
  /// none resolved carries an empty list and a reader shows it without an
  /// amount rather than failing the whole catalog.
  final core.List<BillingPricing> prices;

  /// Reads a `BillingProduct` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static BillingProduct fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingProduct(
      key: wire.field(map, 'key', wire.string),
      label: wire.field(map, 'label', wire.string),
      granted_capabilities: wire.field(
        map,
        'granted_capabilities',
        wire.listOf(Capability.fromJson),
      ),
      unit_kind: wire.field(map, 'unit_kind', BillingUnitKind.fromJson),
      contact_sales_only: wire.field(map, 'contact_sales_only', wire.boolean),
      prices: wire.field(map, 'prices', wire.listOf(BillingPricing.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'key': key,
    'label': label,
    'granted_capabilities': granted_capabilities,
    'unit_kind': unit_kind,
    'contact_sales_only': contact_sales_only,
    'prices': [for (final e0 in prices) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingProduct &&
          other.key == key &&
          other.label == label &&
          wire.same(other.granted_capabilities, granted_capabilities) &&
          other.unit_kind == unit_kind &&
          other.contact_sales_only == contact_sales_only &&
          wire.same(other.prices, prices));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    key,
    label,
    wire.hashOf(granted_capabilities),
    unit_kind,
    contact_sales_only,
    wire.hashOf(prices),
  ]);
}
