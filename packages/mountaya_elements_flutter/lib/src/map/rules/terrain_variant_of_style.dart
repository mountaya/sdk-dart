import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// Answers which variant of [terrain] the document at [style] is, or `null`
/// where the terrain's two variants are that one document, or neither is.
///
/// A variant's address is read as the `Uri` the map is drawn from, as
/// `baseMapOf` reads it, so a style the base map set compares as that one.
tile_schema.TerrainVariant? terrainVariantOfStyle(
  tile_schema.Terrain terrain,
  Uri? style,
) {
  if (style == null) return null;
  final light = Uri.tryParse(terrain.variants.light.style.url) == style;
  final dark = Uri.tryParse(terrain.variants.dark.style.url) == style;
  if (light && !dark) return tile_schema.TerrainVariant.light;
  if (dark && !light) return tile_schema.TerrainVariant.dark;
  return null;
}
