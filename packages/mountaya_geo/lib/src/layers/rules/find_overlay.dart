import 'package:mountaya_client/tile_schema.dart' as tile_schema;

import '../contracts/category_overlays.dart';
import '../contracts/layers.dart';
import '../contracts/overlay_kind.dart';

/// The slug of the one category of the layers catalogue whose overlays stack.
const String enrichmentCategorySlug = 'enrichment';

/// The kind of overlay [category] holds: an enrichment where its slug is
/// [enrichmentCategorySlug], exactly, and a classic overlay for every other
/// category.
OverlayKind overlayKindOf(CategoryOverlays category) =>
    category.slug == enrichmentCategorySlug
    ? OverlayKind.enrichment
    : OverlayKind.classic;

/// The overlay of the layers catalogue [layers] that [slug] names
/// (`geo.layers.overlay-lookup`): the first overlay carrying the slug,
/// exactly as the catalogue spells it, reading the categories in the
/// catalogue's order and each one's overlays in its own, among the categories
/// of [kind] where a kind is named.
///
/// `null` where none carries it, and where only an overlay of the other kind
/// does.
tile_schema.Overlay? findOverlay(
  Layers layers,
  String slug, {
  OverlayKind? kind,
}) {
  for (final category in layers.overlays) {
    if (kind != null && overlayKindOf(category) != kind) continue;
    for (final overlay in category.children) {
      if (overlay.slug == slug) return overlay;
    }
  }
  return null;
}
