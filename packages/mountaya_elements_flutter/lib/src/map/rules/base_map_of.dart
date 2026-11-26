import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// Answers the base map a terrain slug names (`map.basemap.terrain`): the
/// catalogue's terrain of slug [slug], matched exactly, or its first terrain
/// where [slug] is `null`, and the document of its [variant], the dark one
/// where [variant] is dark and the light one otherwise.
///
/// A terrain whose two variants are one document draws that document in either.
///
/// The document is the address the catalogue states, as the client keeps its
/// text, read as the `Uri` the map is drawn from: `null` where the catalogue
/// holds no terrain of that slug, or none at all, or where `Uri` reads no
/// address in that text.
(tile_schema.Terrain, Uri)? baseMapOf(
  List<tile_schema.Terrain> terrains,
  String? slug,
  tile_schema.TerrainVariant variant,
) {
  tile_schema.Terrain? found;
  for (final terrain in terrains) {
    if (slug == null || terrain.slug == slug) {
      found = terrain;
      break;
    }
  }
  if (found == null) return null;
  final rendition = variant == tile_schema.TerrainVariant.dark
      ? found.variants.dark
      : found.variants.light;
  final document = Uri.tryParse(rendition.style.url);
  return document == null ? null : (found, document);
}
