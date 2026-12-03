// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'address.dart';
import 'billing_info_tax_id_params.dart';

/// A change to an organization's billing information. Every field is optional
/// and every field present is a replacement, so a form that submits the whole
/// record writes the whole record and one that submits a single group leaves
/// the rest as it stands.
///
/// What each field does when it is absent, present, or present and empty:
/// - `name` absent leaves the invoicing name as it is. Present and empty
///   restores the organization's own name rather than clearing it, which is why
///   no minimum length is declared; any other value is at least two characters.
/// - `email` absent leaves the invoicing address as it is.
/// - `address` absent leaves the address as it is. An address object whose
///   fields are all empty clears it.
/// - `tax_id` absent leaves the tax identifier as it is. A `tax_id` with an
///   empty value clears it, and one with a value replaces it.
final class BillingInfoUpdateParams {
  /// Creates a `BillingInfoUpdateParams` from the properties it is given.
  const BillingInfoUpdateParams({
    this.name,
    this.email,
    this.address,
    this.tax_id,
  });

  /// The name to address invoices to. Present and empty restores the
  /// organization's own name, which is why no minimum is declared: any OTHER
  /// value is at least two characters, and the empty string is the one way to
  /// ask for the default back. A minimum here would take that away from every
  /// generated client.
  final core.String? name;

  /// The address to send invoices and payment notices to. Optional and not
  /// nullable: omit it to keep the current address.
  final core.String? email;

  /// The billing address to write. Optional and not nullable: omit it to keep
  /// the address on file; an object whose fields are all empty clears it.
  final Address? address;

  /// The tax identifier to register. Optional and not nullable: omit it to keep
  /// the one on file; a `value` of the empty string clears it.
  final BillingInfoTaxIdParams? tax_id;

  /// Reads a `BillingInfoUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static BillingInfoUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return BillingInfoUpdateParams(
      name: wire.fieldOrNull(map, 'name', wire.string),
      email: wire.fieldOrNull(map, 'email', wire.string),
      address: wire.fieldOrNull(map, 'address', Address.fromJson),
      tax_id: wire.fieldOrNull(map, 'tax_id', BillingInfoTaxIdParams.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': ?name,
    'email': ?email,
    'address': ?address?.toJson(),
    'tax_id': ?tax_id?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is BillingInfoUpdateParams &&
          other.name == name &&
          other.email == email &&
          other.address == address &&
          other.tax_id == tax_id);

  @core.override
  core.int get hashCode => core.Object.hashAll([name, email, address, tax_id]);
}
