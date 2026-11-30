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

import 'meter_dimension.dart';

/// One line of a subscription: what is being billed, how much of it, and the
/// usage dimension it reports against when it is metered. No line states how
/// often it bills, because there is nothing to choose: the Data API line is
/// metered and billed by the month.
final class OrganizationSubscriptionItem {
  /// Creates an `OrganizationSubscriptionItem` from the properties it is given.
  const OrganizationSubscriptionItem({
    required this.price_id,
    required this.quantity,
    this.meter,
  });

  /// Identifier of the price this line bills at.
  final core.String price_id;

  /// How many units the line bills. On a metered line, which the Data API line
  /// is, it says nothing about what was used, which is read from the usage
  /// operations; a count of units billed as such is carried only by a line of a
  /// subscription Mountaya arranged separately.
  final core.int quantity;

  /// The usage dimension this line is metered on. Absent on a line billed by a
  /// count of units rather than by usage, which only a subscription Mountaya
  /// arranged separately carries.
  final MeterDimension? meter;

  /// Reads an `OrganizationSubscriptionItem` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationSubscriptionItem fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSubscriptionItem(
      price_id: wire.field(map, 'price_id', wire.string),
      quantity: wire.field(map, 'quantity', wire.integer),
      meter: wire.fieldOrNull(map, 'meter', MeterDimension.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'price_id': price_id,
    'quantity': quantity,
    'meter': ?meter,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSubscriptionItem &&
          other.price_id == price_id &&
          other.quantity == quantity &&
          other.meter == meter);

  @core.override
  core.int get hashCode => core.Object.hashAll([price_id, quantity, meter]);
}
