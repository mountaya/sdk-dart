import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/marker_image.dart';
import 'package:mountaya_elements_flutter/src/map/rules/read_marker_image_id.dart';
import 'package:mountaya_elements_flutter/src/map/rules/road_access_layers_of.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  test('a glyph is found by its name\'s code units, so a precomposed name and '
      'its decomposed spelling are two', () {
    final set = GlyphSet.of(
      'accented',
      GlyphSetPaint.fill,
      markup: const {'café': '<circle cx="12" cy="12" r="4"/>'},
    );
    if (set == null) fail('the set cannot be drawn');
    expect(
      readMarkerImageId('poi-icon-café-1C7ED6', set),
      const MarkerImage('café', '#1C7ED6'),
    );
    expect(readMarkerImageId('poi-icon-café-1c7ed6', set), isNull);
  });

  test('the glyph and the colour follow the prefix, the colour written small '
      'with one leading `#` dropped', () {
    expect(
      markerSpriteId('poi-icon-', 'mountain', '#5D4037'),
      'poi-icon-mountain-5d4037',
    );
    expect(
      markerSpriteId('poi-icon-', 'map-pin', '1c7ed6'),
      'poi-icon-map-pin-1c7ed6',
    );
    expect(
      markerSpriteId('poi-icon-', 'map-pin', '##1C7ED6'),
      'poi-icon-map-pin-#1c7ed6',
    );
  });

  test('a letter outside ASCII is kept as written', () {
    expect(markerSpriteId('poi-icon-', 'point', '#Éİ'), 'poi-icon-point-Éİ');
  });

  test("a point of interest's and a restricted stretch's ids read back as "
      'their sprites', () {
    final set = GlyphSet.of(
      'held',
      GlyphSetPaint.fill,
      markup: {
        'mountain': '<circle cx="12" cy="12" r="4"/>',
        roadAccessGlyph(RoadAccessKind.permit): '<path d="M0 0h1"/>',
      },
    );
    if (set == null) fail('the set cannot be drawn');
    expect(
      readMarkerImageId(poiIconImageId('mountain', '#5D4037'), set)?.glyph,
      'mountain',
    );
    expect(
      readMarkerImageId(
        roadAccessIconImageId(RoadAccessKind.permit),
        set,
      )?.glyph,
      roadAccessGlyph(RoadAccessKind.permit),
    );
  });
}
