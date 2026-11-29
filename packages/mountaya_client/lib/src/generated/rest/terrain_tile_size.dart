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

/// Edge length in pixels of one terrain raster tile. Only 512 is served: the
/// terrain sources are published as 512px tiles, and a client that assumed 256
/// would request four times as many tiles for the same ground.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from an `int`: compare
/// values.
extension type const TerrainTileSize(core.int value) implements core.int {
  /// A 512 by 512 pixel tile, the only size the terrain sources publish.
  static const TerrainTileSize size512 = TerrainTileSize(512);

  /// Reads a `TerrainTileSize` from its wire value, which may be one this build
  /// has never seen.
  static TerrainTileSize fromJson(core.Object? json) =>
      TerrainTileSize(wire.integer(json));
}
