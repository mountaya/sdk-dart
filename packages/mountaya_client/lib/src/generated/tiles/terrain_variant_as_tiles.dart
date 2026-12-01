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

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;
import 'terrain_tile_size.dart';

/// A terrain rendition as a tile source alone, referenced by the URL of its
/// TileJSON document, together with the tile size to declare when the source is
/// added to a map. Declaring a different size offsets every zoom level.
final class TerrainVariantAsTiles {
  /// Creates a `TerrainVariantAsTiles` from the properties it is given.
  const TerrainVariantAsTiles({required this.size, required this.url});

  /// The tile size to declare when this source is added to a map. Only one
  /// value is served, and declaring a different one offsets every zoom level.
  final TerrainTileSize size;

  /// URL of the TileJSON document describing this rendition's tiles: where they
  /// are fetched from, their zoom range and their attribution. It is the Tile
  /// API's `getTerrainTileJson`, whose tile template is the Tile API's
  /// `getTerrainTile`, so the tiles are drawn under the credential a map sends
  /// there, and no URL carries a credential of Mountaya's. It is a resolvable
  /// address rather than a tile template, so register it as the source's `url`
  /// rather than among its `tiles`, and hand it to the map renderer unmodified.
  /// Uncapped, unlike a URL a caller supplies: Mountaya issues this one, so
  /// there is no untrusted input for a ceiling to bound.
  final rfc3986.Url url;

  /// Reads a `TerrainVariantAsTiles` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static TerrainVariantAsTiles fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainVariantAsTiles(
      size: wire.field(map, 'size', TerrainTileSize.fromJson),
      url: wire.field(map, 'url', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'size': size, 'url': url};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainVariantAsTiles &&
          other.size == size &&
          other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([size, url]);
}
