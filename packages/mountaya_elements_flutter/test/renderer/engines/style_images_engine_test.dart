import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/map/rules/describe_marker_pin.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/style_images_engine.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// The width and the height a PNG's header states, in pixels.
(int, int) _pngSize(Uint8List png) {
  final header = ByteData.sublistView(png);
  return (header.getUint32(16), header.getUint32(20));
}

void main() {
  test('the ids a layer names are read through its expressions', () {
    final ids = answeredIdsIn([
      {
        'line-pattern': [
          'match',
          ['get', 'kind'],
          'forbidden',
          'road-access-stripe-forbidden',
          'road-access-stripe-restricted',
        ],
      },
      {'icon-image': 'poi-icon-food-f76707', 'text-field': '{name}'},
    ]);
    expect(ids, {
      'road-access-stripe-forbidden',
      'road-access-stripe-restricted',
      'poi-icon-food-f76707',
    });
  });

  test('an id built from a feature reads as the Tile API builds it', () {
    const expression = [
      'concat',
      'section-icon-',
      [
        'coalesce',
        ['get', 'icon'],
        'map-pin',
      ],
      '-',
      [
        'downcase',
        [
          'slice',
          [
            'coalesce',
            ['get', 'color'],
            '#3b82f6',
          ],
          1,
        ],
      ],
    ];
    expect(
      idBuiltBy(expression, {'icon': 'hut', 'color': '#FF0000'}),
      'section-icon-hut-ff0000',
    );
    expect(idBuiltBy(expression, const {}), 'section-icon-map-pin-3b82f6');
    expect(
      idBuiltBy(
        [
          'match',
          ['get', 'kind'],
          ['a', 'b'],
          'poi-icon-hut-111111',
          'poi-icon-food-222222',
        ],
        {'kind': 'b'},
      ),
      'poi-icon-hut-111111',
    );
    expect(idBuiltBy(['case', true, 'x', 'y'], const {}), isNull);
  });

  testWidgets('each image the map answers is painted once a style', (
    tester,
  ) async {
    final added = <(String, int, double)>[];
    final images = StyleImagesEngine(
      glyphs: GlyphSet.marker,
      pixelRatio: 2,
      add: (id, png, ratio) async => added.add((id, png.length, ratio)),
    );
    await tester.runAsync(() async {
      images.ensure([
        'road-access-stripe-permit',
        'section-icon-camping-1c7ed6',
        'section-icon-no-such-glyph-1c7ed6',
        'road-access-stripe-nothing',
        'elsewhere',
      ]);
      images.ensure(['road-access-stripe-permit']);
      for (var turn = 0; turn < 50 && added.length < 2; turn += 1) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect([for (final (id, _, _) in added) id]..sort(), [
      'road-access-stripe-permit',
      'section-icon-camping-1c7ed6',
    ]);
    for (final (_, bytes, ratio) in added) {
      expect(bytes, greaterThan(0));
      expect(ratio, 2);
    }
    expect(images.added, hasLength(2));
    images.reset();
    expect(images.added, isEmpty);
  });

  testWidgets('a sprite is 48 logical pixels, a stripe tile 16 and a pin 28, '
      'each painted at the device\'s pixel ratio', (tester) async {
    final added = <String, (int, int, double)>{};
    final images = StyleImagesEngine(
      glyphs: GlyphSet.marker,
      pixelRatio: 3,
      add: (id, png, ratio) async {
        final (width, height) = _pngSize(png);
        added[id] = (width, height, ratio);
      },
    );
    await tester.runAsync(() async {
      images
        ..ensure(['section-icon-camping-1c7ed6', 'road-access-stripe-permit'])
        ..ensurePin(
          'pin',
          describeMarkerPin(set: GlyphSet.marker),
          const Color(0xff1c7ed6),
        );
      for (var turn = 0; turn < 50 && added.length < 3; turn += 1) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    // MapLibre shows an image of a pixel ratio of 3 a third as wide.
    expect(added, {
      'section-icon-camping-1c7ed6': (144, 144, 3.0),
      'road-access-stripe-permit': (48, 48, 3.0),
      'pin': (84, 84, 3.0),
    });
  });
}
