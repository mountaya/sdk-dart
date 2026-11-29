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

/// What a Tile API request asked for, as the usage report groups it. The values
/// follow the tile routes, which is why two of them are plural: `itineraries`
/// is the aggregate layer covering every itinerary, where `itinerary` is one
/// itinerary's own geometry.
///
/// Every figure names the resource its request asked for, a request refused or
/// failed in the checks before its route ran included, on the products the
/// organization's agreement grants, the key's scope or the rate limit: it is
/// recorded under the resource its address names. A request that names none is
/// counted nowhere: an address no route serves, an identifier that does not
/// parse, and an overlay or a terrain the catalog does not list. Nor is a
/// request refused for its key, its session token or its calling page.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageTileResourceType(core.String value)
    implements core.String {
  /// Tiles for ONE itinerary's geometry, counted from getItineraryTile.
  static const UsageTileResourceType itinerary = UsageTileResourceType(
    'itinerary',
  );

  /// Tiles for the aggregate layer covering EVERY itinerary the caller reaches,
  /// counted from getItinerariesTile.
  static const UsageTileResourceType itineraries = UsageTileResourceType(
    'itineraries',
  );

  /// Zone tiles.
  static const UsageTileResourceType zones = UsageTileResourceType('zones');

  /// Overlay tiles, such as hillshade or snow depth.
  static const UsageTileResourceType overlay = UsageTileResourceType('overlay');

  /// Tiles for the contents of one collection.
  static const UsageTileResourceType collection = UsageTileResourceType(
    'collection',
  );

  /// The base map, served through the Tile API: a terrain's style, TileJSON
  /// documents and tiles, the tiles of the sources its style draws, its sprites
  /// and glyphs, and the elevation raster. Recorded so the organization sees
  /// what its maps draw, and never counted toward its per-minute limit or its
  /// monthly allowance, whatever surface the request comes from. A base-map
  /// request refused, or failed, in the checks before its route ran is recorded
  /// here too, unless it names a terrain the catalog does not list, which is
  /// counted nowhere.
  static const UsageTileResourceType terrain = UsageTileResourceType('terrain');

  /// Reads a `UsageTileResourceType` from its wire value, which may be one this
  /// build has never seen.
  static UsageTileResourceType fromJson(core.Object? json) =>
      UsageTileResourceType(wire.string(json));
}
