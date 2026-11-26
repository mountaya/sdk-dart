import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// The layers catalogue the Tile API answers: every terrain and overlay a
/// credential draws, the overlays grouped in categories, in the catalogue's
/// order.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef Layers = tile_schema.Layers;
