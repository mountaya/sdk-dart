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

/// Coarse classification of a geocoded place. Used both as a response field on
/// Place (clients can render category-specific UI) and as the dimension along
/// which PlaceCategoriesInput filters forward / reverse geocoding output.
///
/// This is a different axis from GeocodeLayer, and a Place carries both: the
/// layer is the scope the geocoder resolved to, this is the coarse kind of
/// thing the result is. Only COUNTRY is spelled the same in both. Read them
/// independently.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const PlaceCategory(core.String value) implements core.String {
  /// Populated places like cities, towns, villages, hamlets, and suburbs.
  static const PlaceCategory populatedPlace = PlaceCategory('POPULATED_PLACE');

  /// Administrative boundaries like regions, counties, departments, districts,
  /// and localities.
  static const PlaceCategory administrativeArea = PlaceCategory(
    'ADMINISTRATIVE_AREA',
  );

  /// Country-level results such as France or Switzerland.
  static const PlaceCategory country = PlaceCategory('COUNTRY');

  /// Natural features like mountain peaks, lakes, glaciers, rivers, and
  /// forests.
  static const PlaceCategory naturalFeature = PlaceCategory('NATURAL_FEATURE');

  /// Transit stations like train stations, bus terminals, airports, and cable
  /// car stations.
  static const PlaceCategory transitStation = PlaceCategory('TRANSIT_STATION');

  /// Amenities like cafes, restaurants, shops, tourist attractions, and leisure
  /// venues.
  static const PlaceCategory amenity = PlaceCategory('AMENITY');

  /// Addresses like streets, house numbers, and postcodes.
  static const PlaceCategory address = PlaceCategory('ADDRESS');

  /// Catch-all for places that do not fit any of the other categories.
  static const PlaceCategory other = PlaceCategory('OTHER');

  /// Reads a `PlaceCategory` from its wire value, which may be one this build
  /// has never seen.
  static PlaceCategory fromJson(core.Object? json) =>
      PlaceCategory(wire.string(json));
}
