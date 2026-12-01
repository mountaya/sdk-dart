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

/// Edge length in pixels of one raster tile. Pass it to the `tileSize` option
/// of `map.addSource()`. Omitted for vector sources, which have no pixel size
/// of their own.
///
/// These two values are the only ones a source can carry, and the raster
/// overlay sources all carry 512, so a client may switch on them exhaustively
/// rather than treating this as an open integer. Declaring a size the source
/// does not serve offsets every zoom level rather than failing, which is why
/// the set is closed: read it off the source instead of assuming one.
///
/// The terrain sources publish 512 alone, which `TerrainTileSize` declares on
/// its own for the variant that carries nothing else.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from an `int`: compare
/// values.
extension type const TileSourceSize(core.int value) implements core.int {
  /// A 256 by 256 pixel tile, the classic web-map size.
  static const TileSourceSize size256 = TileSourceSize(256);

  /// A 512 by 512 pixel tile, covering the same ground as four 256px tiles at
  /// one zoom deeper.
  static const TileSourceSize size512 = TileSourceSize(512);

  /// Reads a `TileSourceSize` from its wire value, which may be one this build
  /// has never seen.
  static TileSourceSize fromJson(core.Object? json) =>
      TileSourceSize(wire.integer(json));
}
