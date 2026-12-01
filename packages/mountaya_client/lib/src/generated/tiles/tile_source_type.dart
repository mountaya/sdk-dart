// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// Source kind. `vector` for Mapbox Vector Tile sources (itineraries, zones,
/// and the weather, snow and POI overlays), `raster` for image overlays (the
/// terrain analyses, such as slope steepness and aspect/slope), and
/// `raster-dem` for elevation-encoded sources that drive hillshade and terrain.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const TileSourceType(core.String value) implements core.String {
  /// Mapbox Vector Tile source, carrying itinerary, zone, weather and POI
  /// geometry.
  static const TileSourceType vector = TileSourceType('vector');

  /// Raster image source, used for terrain analysis overlays such as slope
  /// steepness.
  static const TileSourceType raster = TileSourceType('raster');

  /// Elevation-encoded raster source driving hillshade and 3D terrain.
  static const TileSourceType rasterDem = TileSourceType('raster-dem');

  /// Reads a `TileSourceType` from its wire value, which may be one this build
  /// has never seen.
  static TileSourceType fromJson(core.Object? json) =>
      TileSourceType(wire.string(json));
}
