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

import '../../transport/contracts/url.dart' as rfc3986;
import '../wire.dart' as wire;
import 'elevation_tile_size.dart';

/// The elevation raster a map bakes its relief from: a `raster-dem` source
/// whose pixels encode height rather than colour.
///
/// It is not a layer a caller turns on. Nothing draws it, and a map that adds
/// it as an ordinary source shows a garish false-colour image. It is consumed
/// as the terrain source a renderer reads heights out of, which is what turns a
/// flat base map into a three-dimensional one and what a hillshade or a slope
/// reading is computed against.
///
/// Served through a TileJSON document rather than a tile template, because a
/// renderer needs the encoding, bounds and zoom range before it can decode a
/// single pixel.
final class Elevation {
  /// Creates an `Elevation` from the properties it is given.
  const Elevation({
    required this.id,
    required this.tile_size,
    required this.url,
  });

  /// Identifier of the elevation raster. It belongs to no terrain, so it has an
  /// identifier of its own, which stays the same across releases.
  final core.String id;

  /// The tile size to declare when this source is added to a map. Only one
  /// value is served, and declaring a different one offsets every zoom level.
  final ElevationTileSize tile_size;

  /// URL of the TileJSON document describing the elevation source, ready to
  /// hand to a map renderer unmodified. It is the Tile API's
  /// `getElevationTileJson`, whose tile template is the Tile API's
  /// `getElevationTile`, so the heights are drawn under the credential a map
  /// sends there, and no URL carries a credential of Mountaya's. Uncapped,
  /// unlike a URL a caller supplies: Mountaya issues this one, so there is no
  /// untrusted input for a ceiling to bound.
  final rfc3986.Url url;

  /// Reads an `Elevation` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static Elevation fromJson(core.Object? json) {
    final map = wire.object(json);
    return Elevation(
      id: wire.field(map, 'id', wire.string),
      tile_size: wire.field(map, 'tile_size', ElevationTileSize.fromJson),
      url: wire.field(map, 'url', wire.url),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'id': id,
    'tile_size': tile_size,
    'url': url,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Elevation &&
          other.id == id &&
          other.tile_size == tile_size &&
          other.url == url);

  @core.override
  core.int get hashCode => core.Object.hashAll([id, tile_size, url]);
}
