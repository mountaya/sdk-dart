import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// One layer a tile specification draws: its type, the source layer its
/// features ride in, and the zoom window it paints across.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef TileLayer = tile_schema.TileLayer;
