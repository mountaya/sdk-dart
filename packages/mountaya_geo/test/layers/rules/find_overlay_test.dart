import 'package:mountaya_client/mountaya_client.dart' show Url;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

const tile_schema.Locales _noLocales = tile_schema.Locales(
  de: null,
  en: null,
  es: null,
  fr: null,
  it: null,
  ja: null,
  zh: null,
);

/// The overlay [slug] names, with a placeholder in every other member.
tile_schema.Overlay _overlay(String slug) => tile_schema.Overlay(
  capabilities: const tile_schema.OverlayCapabilities(
    client: tile_schema.OverlaySupportedCapabilities(timestamp: false),
    server: tile_schema.OverlaySupportedCapabilities(timestamp: false),
  ),
  content_type: tile_schema.OverlayContentType.png,
  id: slug,
  locales: _noLocales,
  slug: slug,
  sources: const [],
);

/// The catalogue holding [overlays] in one classic category.
Layers _catalogue(List<tile_schema.Overlay> overlays) => tile_schema.Layers(
  elevation: tile_schema.Elevation(
    id: 'elevation',
    tile_size: tile_schema.ElevationTileSize.size512,
    url: Url('https://tiles.example.invalid/elevation'),
  ),
  itineraries: _overlay('itineraries'),
  overlays: [
    tile_schema.CategoryOverlays(
      children: overlays,
      id: 'culture',
      locales: _noLocales,
      slug: 'culture',
    ),
  ],
  terrains: const [],
  zones: _overlay('zones'),
);

void main() {
  // `CONTRACT-GAPS.md`: two spellings of one text under canonical equivalence
  // are two texts, a Dart string comparing what was written.
  test('a slug canonically equivalent to an overlay\'s names none', () {
    final layers = _catalogue([_overlay('caf\u{e9}s')]);
    expect(findOverlay(layers, 'caf\u{e9}s')?.slug, 'caf\u{e9}s');
    expect(findOverlay(layers, 'cafe\u{301}s'), isNull);
  });
}
