// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'terrain_variant_as_style.dart';
import 'terrain_variant_as_tiles.dart';

/// One rendition of a terrain, offered in both consumable forms. `style` is a
/// complete map style document, for a client that renders the terrain as-is;
/// `tiles` is the tile source alone, described by a TileJSON document, for a
/// client composing its own style. The two describe the same map, so consume
/// one, not both.
final class TerrainVariantConfig {
  /// Creates a `TerrainVariantConfig` from the properties it is given.
  const TerrainVariantConfig({required this.style, required this.tiles});

  /// This rendition as a complete map style document, for a client that renders
  /// the terrain as it is given.
  final TerrainVariantAsStyle style;

  /// This rendition as a tile source alone, described by a TileJSON document,
  /// for a client composing a style of its own.
  final TerrainVariantAsTiles tiles;

  /// Reads a `TerrainVariantConfig` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static TerrainVariantConfig fromJson(core.Object? json) {
    final map = wire.object(json);
    return TerrainVariantConfig(
      style: wire.field(map, 'style', TerrainVariantAsStyle.fromJson),
      tiles: wire.field(map, 'tiles', TerrainVariantAsTiles.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'style': style.toJson(),
    'tiles': tiles.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TerrainVariantConfig &&
          other.style == style &&
          other.tiles == tiles);

  @core.override
  core.int get hashCode => core.Object.hashAll([style, tiles]);
}
