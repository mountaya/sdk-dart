import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a set keeps a copy of its markup', () {
    final markup = {'hut': '<path d="M0 0"/>'};
    final set = GlyphSet.of('mine', GlyphSetPaint.stroke, markup: markup);
    markup['peak'] = '<path d="M1 1"/>';

    expect(set?.markup.keys, ['hut']);
  });

  test('two sets of the same name and markup, drawn alike, are equal', () {
    GlyphSet? build() => GlyphSet.of(
      'mine',
      GlyphSetPaint.fill,
      strokeWidth: 1.5,
      markup: const {'hut': '<path d="M0 0"/>'},
    );
    expect(build(), build());
    expect(build().hashCode, build().hashCode);
    expect(
      build(),
      isNot(GlyphSet.of('mine', GlyphSetPaint.fill, markup: const {})),
    );
  });

  test("a chain is named after its sets and chains further as a set does", () {
    final licensed = GlyphSet.of(
      'licensed',
      GlyphSetPaint.stroke,
      markup: const {'hut': '<path d="M9 9"/>'},
    );
    final chain = GlyphSet.chaining([?licensed, GlyphSet.marker]);
    final again = GlyphSet.chaining([?chain, GlyphSet.control]);

    expect(chain?.name, 'licensed+marker');
    expect(chain?.markup['hut'], '<path d="M9 9"/>');
    expect(chain?.markup['airport'], GlyphSet.marker.markup['airport']);
    expect(again?.name, 'licensed+marker+control');
    expect(GlyphSet.chaining(const []), isNull);
  });

  // `CONTRACT-GAPS.md` asks whether two names written alike with different scalars are one glyph:
  // a set keys its names by UTF-16 code unit, as `sdk-kotlin`'s does.
  test(
    'two spellings of one name under canonical equivalence are two glyphs',
    () {
      final set = GlyphSet.of(
        'mine',
        GlyphSetPaint.stroke,
        markup: const {'caf\u00e9': '<path d="M0 0"/>'},
      );
      expect(set?.markup.containsKey('caf\u00e9'), isTrue);
      expect(set?.markup.containsKey('cafe\u0301'), isFalse);

      final both = GlyphSet.of(
        'mine',
        GlyphSetPaint.stroke,
        markup: const {
          'caf\u00e9': '<path d="M0 0"/>',
          'cafe\u0301': '<path d="M1 1"/>',
        },
      );
      final chain = GlyphSet.chaining([?both, GlyphSet.marker]);
      expect(chain?.markup['caf\u00e9'], '<path d="M0 0"/>');
      expect(chain?.markup['cafe\u0301'], '<path d="M1 1"/>');
    },
  );

  test('the bundled sets are the ones the glyph table holds', () {
    expect(GlyphSet.marker.name, 'marker');
    expect(GlyphSet.control.name, 'control');
    expect(GlyphSet.marker.markup, contains(waypointFallbackGlyph));
    for (final amenity in waypointAmenities) {
      expect(GlyphSet.marker.markup, contains(amenityGlyph(amenity)));
    }
  });
}
