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

/// The tax identifier to write with a billing information update. The type is
/// optional and resolves to `eu_vat` when omitted; any other type the payment
/// provider recognizes is registered as given. An empty value clears whatever
/// tax identifier is on file.
final class BillingInfoTaxIdParams {
  /// Creates a `BillingInfoTaxIdParams` from the properties it is given.
  const BillingInfoTaxIdParams({required this.value, this.type});

  /// The registration number, for example a VAT number. An empty string clears
  /// the tax identifier already on file.
  final core.String value;

  /// Which register the value belongs to. Optional, and resolves to `eu_vat`
  /// when omitted. The vocabulary is the payment provider's rather than this
  /// contract's, so what is declared here is the length ceiling; a type the
  /// provider does not recognize is refused with a `400`.
  ///
  /// Left out, the server applies the default the contract states.
  final core.String? type;

  /// Reads a `BillingInfoTaxIdParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static BillingInfoTaxIdParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingInfoTaxIdParams(
      value: wire.field(map, 'value', wire.string),
      type: wire.fieldOrNull(map, 'type', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'value': value,
    'type': ?type,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingInfoTaxIdParams &&
          other.value == value &&
          other.type == type);

  @core.override
  core.int get hashCode => core.Object.hashAll([value, type]);
}
