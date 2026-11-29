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

/// A postal billing address. The same shape on both sides of the exchange: it
/// is what a read of the billing information returns and what an update sends,
/// so a client reads one, edits a field and writes it back without reshaping
/// it. Every field is optional, and an object whose fields are all empty clears
/// the address.
final class Address {
  /// Creates an `Address` from the properties it is given.
  const Address({
    this.line1,
    this.line2,
    this.city,
    this.postal_code,
    this.state,
    this.country,
  });

  /// The street address, PO box or company name.
  final core.String? line1;

  /// The apartment, suite, unit or building.
  final core.String? line2;

  /// The city, district, suburb, town or village.
  final core.String? city;

  /// The postal or ZIP code.
  final core.String? postal_code;

  /// The state, county, province or region.
  final core.String? state;

  /// The two-letter ISO 3166-1 alpha-2 country code. An empty value clears the
  /// country; any other value is exactly two characters.
  final core.String? country;

  /// Reads an `Address` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Address fromJson(core.Object? json) {
    final map = wire.object(json);
    return Address(
      line1: wire.fieldOrNull(map, 'line1', wire.string),
      line2: wire.fieldOrNull(map, 'line2', wire.string),
      city: wire.fieldOrNull(map, 'city', wire.string),
      postal_code: wire.fieldOrNull(map, 'postal_code', wire.string),
      state: wire.fieldOrNull(map, 'state', wire.string),
      country: wire.fieldOrNull(map, 'country', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'line1': ?line1,
    'line2': ?line2,
    'city': ?city,
    'postal_code': ?postal_code,
    'state': ?state,
    'country': ?country,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Address &&
          other.line1 == line1 &&
          other.line2 == line2 &&
          other.city == city &&
          other.postal_code == postal_code &&
          other.state == state &&
          other.country == country);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([line1, line2, city, postal_code, state, country]);
}
