import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// One category of the layers catalogue: its slug, its names per language,
/// and the overlays it groups, in the catalogue's order.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef CategoryOverlays = tile_schema.CategoryOverlays;
