// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Geocoding result layer. Indicates the administrative or feature scope of a
/// geocoded place, ordered from coarsest (country) to finest (house, natural
/// feature).
///
/// This is a different axis from PlaceCategory, and a Place carries both. The
/// layer is the scope the geocoder resolved to and is what `layers` filters on;
/// the category is the coarse kind of thing the result is and is what
/// PlaceCategoriesInput filters on. Only COUNTRY is spelled the same in both,
/// and even there the two answer different questions. Read them independently.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const GeocodeLayer(core.String value) implements core.String {
  /// Country-level administrative boundary.
  static const GeocodeLayer country = GeocodeLayer('COUNTRY');

  /// Region or state within a country.
  static const GeocodeLayer region = GeocodeLayer('REGION');

  /// County or department within a region.
  static const GeocodeLayer county = GeocodeLayer('COUNTY');

  /// City, town, or village.
  static const GeocodeLayer city = GeocodeLayer('CITY');

  /// District or neighborhood within a city.
  static const GeocodeLayer district = GeocodeLayer('DISTRICT');

  /// Postal code area.
  static const GeocodeLayer postcode = GeocodeLayer('POSTCODE');

  /// Street or road.
  static const GeocodeLayer street = GeocodeLayer('STREET');

  /// House or building address.
  static const GeocodeLayer house = GeocodeLayer('HOUSE');

  /// Point of interest.
  static const GeocodeLayer poi = GeocodeLayer('POI');

  /// Natural feature such as a mountain, lake, or forest.
  static const GeocodeLayer natural = GeocodeLayer('NATURAL');

  /// Reads a `GeocodeLayer` from its wire value, which may be one this build
  /// has never seen.
  static GeocodeLayer fromJson(core.Object? json) =>
      GeocodeLayer(wire.string(json));
}
