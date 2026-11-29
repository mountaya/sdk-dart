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

/// A tax identifier held against the organization's billing account, such as an
/// EU VAT number. It is returned as it was registered: the value is what the
/// organization entered, and the type says which register that value belongs
/// to.
final class TaxId {
  /// Creates a `TaxId` from the properties it is given.
  const TaxId({required this.type, required this.value});

  /// Which register the value belongs to, `eu_vat` for an EU VAT number. When
  /// an update supplies a value and no type, the type is `eu_vat` rather than a
  /// refusal. The vocabulary is the payment provider's rather than this
  /// contract's, so what is declared here is the same length ceiling the update
  /// parameter declares.
  final core.String type;

  /// The registration number, for example a VAT number. The same ceiling the
  /// update parameter declares, because it is the same value read back.
  final core.String value;

  /// Reads a `TaxId` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static TaxId fromJson(core.Object? json) {
    final map = wire.object(json);
    return TaxId(
      type: wire.field(map, 'type', wire.string),
      value: wire.field(map, 'value', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'type': type,
    'value': value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TaxId && other.type == type && other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([type, value]);
}
