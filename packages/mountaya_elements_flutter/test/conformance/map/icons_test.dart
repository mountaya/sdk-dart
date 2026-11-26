import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/map/rules/describe_marker_sprite.dart';
import 'package:mountaya_elements_flutter/src/map/rules/read_marker_image_id.dart';
import 'package:mountaya_elements_flutter/src/map/rules/road_access_stripe_pattern.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

void main() {
  // The rules are the map's own, which a consumer observes as the images a
  // map draws, so they are reached as internals.
  conformance('map.icons.marker-sprite', (c) {
    // The sizes and colours the fixture declares are held to a sprite the
    // rule describes, read back through it.
    final reference = heldSet(const ['x']);
    final sample = describeMarkerSprite('x', '#000000', reference);
    if (sample == null) fail('a set holding the glyph draws no sprite of it');
    holdConstants(c, {
      'borderColor': sample.disc.borderColor,
      'borderPx': sample.disc.borderWidth,
      'discRadiusPx': sample.disc.radius,
      'glyphBoxPx': sample.glyph.scale * reference.viewBox,
      'glyphColor': sample.glyph.color,
      'spritePx': sample.size,
    });
    final input = c.inputMap;
    final written = input['set'];
    if (written is! Map<String, Object?>) fail('the input states no `set`');
    final paint = GlyphSetPaint.values
        .where((paint) => paint.name == written['paint'])
        .firstOrNull;
    if (paint == null) fail('`${written['paint']}` is no paint');
    final set = heldSet(
      texts(input['held'], '`held`'),
      paint: paint,
      strokeWidth: (written['strokeWidth'] as num? ?? 2).toDouble(),
      viewBox: (written['viewBox'] as num? ?? 24).toDouble(),
    );
    final sprite = describeMarkerSprite(
      input['glyph'] as String,
      input['color'] as String,
      set,
    );
    expectAgrees(
      sprite == null
          ? null
          : {
              'disc': {
                'border': {
                  'color': sprite.disc.borderColor,
                  'width': sprite.disc.borderWidth,
                },
                'center': sprite.disc.center,
                'fill': sprite.disc.fill,
                'radius': sprite.disc.radius,
              },
              'glyph': {
                'color': sprite.glyph.color,
                'offset': sprite.glyph.offset,
                'scale': sprite.glyph.scale,
              },
              'size': sprite.size,
            },
      c.expect,
    );
  });

  conformance('map.icons.missing-image', (c) {
    // The prefixes are held to the ones the rule reads; the held glyphs are
    // the input every case reads.
    holdConstants(
      c,
      {'prefixes': markerImagePrefixes},
      inputs: const {'heldGlyphs'},
    );
    final constants = c.fixture.constants ?? const {};
    final set = heldSet(texts(constants['heldGlyphs'], '`heldGlyphs`'));
    final image = readMarkerImageId(c.inputMap['id'] as String, set);
    expectAgrees(
      image == null ? null : {'color': image.color, 'glyph': image.glyph},
      c.expect,
    );
    // The id a point of interest's pin names reads back as its sprite, its
    // colour written small.
    if (image != null) {
      final again = readMarkerImageId(
        poiIconImageId(image.glyph, image.color),
        set,
      );
      expectAgrees(
        again == null ? null : {'color': again.color, 'glyph': again.glyph},
        {'color': image.color.toLowerCase(), 'glyph': image.glyph},
      );
    }
  });

  conformance('map.icons.stripe-pattern', (c) {
    // The tile's size, the stripes' width, the ground and every kind's colour
    // are held to what the rule answers for each kind (`roadAccessColor`).
    final patterns = {
      for (final kind in RoadAccessKind.values)
        kind: roadAccessStripePattern(kind),
    };
    for (final pattern in patterns.values) {
      holdConstants(c, {
        'ground': pattern.ground,
        'stripeWidth': pattern.width,
        'tileSize': pattern.size,
        'kindColors': {
          for (final MapEntry(:key, :value) in patterns.entries)
            key.id: value.color,
        },
      });
    }
    final written = c.inputMap['kind'];
    final kind = RoadAccessKind.values
        .where((kind) => kind.id == written)
        .firstOrNull;
    if (kind == null) fail('`$written` is no kind of restricted stretch');
    final pattern = roadAccessStripePattern(kind);
    expectAgrees({
      'color': pattern.color,
      'ground': pattern.ground,
      'lineCap': pattern.lineCap.id,
      'segments': pattern.segments,
      'size': pattern.size,
      'width': pattern.width,
    }, c.expect);
  });
}
