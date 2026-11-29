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

/// Search target entity. Identifies which kind of entity a unified search query
/// should match against.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const SearchTarget(core.String value) implements core.String {
  /// Named places from the geocoder (cities, regions, natural features).
  static const SearchTarget places = SearchTarget('PLACES');

  /// Points of interest such as huts, peaks, parking, and amenities.
  static const SearchTarget pois = SearchTarget('POIS');

  /// Named ways such as trails, paths, and roads.
  static const SearchTarget ways = SearchTarget('WAYS');

  /// Itineraries of your key's organization.
  static const SearchTarget itineraries = SearchTarget('ITINERARIES');

  /// Collections of your key's organization.
  static const SearchTarget collections = SearchTarget('COLLECTIONS');

  /// Zones of your key's organization.
  static const SearchTarget zones = SearchTarget('ZONES');

  /// Reads a `SearchTarget` from its wire value, which may be one this build
  /// has never seen.
  static SearchTarget fromJson(core.Object? json) =>
      SearchTarget(wire.string(json));
}
