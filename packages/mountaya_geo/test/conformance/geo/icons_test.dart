import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  conformance('geo.icons.resolution', (c) {
    expectAgrees({
      'activityMarkerPrefix': activityMarkerPrefix,
      'defaultWaypointColor': defaultWaypointColor,
      'defaultWaypointIcon': defaultWaypointIcon,
      'waypointAmenities': waypointAmenities,
      'waypointFallbackGlyph': waypointFallbackGlyph,
      'waypointIconPrefix': waypointIconPrefix,
    }, c.fixture.constants);
    final input = c.inputMap;
    final answer = switch (input) {
      {'amenity': final String amenity} => amenityGlyph(
        rest_schema.WaypointAmenity(amenity),
      ),
      {'activity': final String activity} => activityMarkerGlyph(
        rest_schema.ActivitySlug(activity),
        _holding(_texts(input['held'])),
      ),
      {'roadAccessKind': final String kind} => roadAccessGlyph(
        RoadAccessKind.values.firstWhere(
          (known) => known.id == kind,
          orElse: () => fail('no road access kind is called `$kind`'),
        ),
      ),
      {'icon': final String icon, 'color': final String color} =>
        waypointSpriteId(rest_schema.WaypointIcon(icon), color),
      // A new waypoint left without its colour or its icon reads the default
      // the SDK publishes for it.
      {'icon': final String icon} when input.length == 1 => waypointSpriteId(
        rest_schema.WaypointIcon(icon),
        defaultWaypointColor,
      ),
      {'color': final String color} when input.length == 1 => waypointSpriteId(
        defaultWaypointIcon,
        color,
      ),
      _ => fail('the case states no input the rule reads'),
    };
    expectAgrees(answer, c.expect);
  });

  conformance('geo.icons.glyph-parse', (c) {
    expectAgrees({
      'attributes': glyphAttributes.toList()..sort(),
      'tags': glyphShapeTags.toList()..sort(),
    }, c.fixture.constants);
    for (final tag in glyphShapeTags) {
      expect(parseGlyph('<$tag/>'), [
        GlyphShape(tag: tag, attributes: const {}),
      ]);
    }
    expectAgrees([
      for (final shape in parseGlyph(c.inputMap['markup'] as String))
        _writtenShape(shape),
    ], c.expect);
  });

  conformance('geo.icons.glyph-paint', (c) {
    final written = _map(c.inputMap['set'], 'set');
    final set =
        GlyphSet.of(
          'case',
          _paint(written['paint']) ?? fail('the set paints neither way'),
          strokeWidth: (written['strokeWidth'] as num).toDouble(),
          markup: const {},
        ) ??
        fail('the case declares a set that is refused');
    final own = glyphPaint(const GlyphShape(tag: 'path', attributes: {}), set);
    expectAgrees({
      'fillRule': own.fillRule.id,
      'lineCap': own.lineCap.id,
      'lineJoin': own.lineJoin.id,
      'miterLimit': own.miterLimit,
    }, c.fixture.constants);
    expectAgrees([
      for (final shape in c.inputMap['shapes'] as List<Object?>)
        _writtenPaint(glyphPaint(_shape(shape), set)),
    ], c.expect);
  });

  conformance('geo.icons.bundled-sets', (c) {
    const sets = {'control': GlyphSet.control, 'marker': GlyphSet.marker};
    expectAgrees({
      for (final MapEntry(:key, :value) in sets.entries)
        key: {
          'paint': value.paint.name,
          'strokeWidth': value.strokeWidth,
          'viewBox': value.viewBox,
        },
    }, c.fixture.constants);
    final named = c.inputMap['set'] as String;
    final set = sets[named] ?? fail('`$named` names no bundled set');
    expectAgrees(set.markup[c.inputMap['glyph'] as String], c.expect);
  });

  conformance('geo.icons.glyph-fallback', (c) {
    expectAgrees({'fallbackGlyph': waypointFallbackGlyph}, c.fixture.constants);
    final input = c.inputMap;
    final set =
        GlyphSet.of(
          'held',
          GlyphSetPaint.stroke,
          markup: {
            for (final glyph in _texts(input['held']))
              glyph: '<path d="M0 0h1"/>',
          },
        ) ??
        fail('a set holding the case\'s glyphs is refused');
    final surface = input['surface'] as String;
    final answer = switch (surface) {
      'place' => _glyph(placeGlyph(input['glyph'] as String?, set)),
      'control' => _glyph(
        set.markup.containsKey(input['glyph'])
            ? input['glyph'] as String
            : null,
      ),
      _ => _badge(input, set, surface),
    };
    expectAgrees(answer, c.expect);
  });

  conformance('geo.icons.glyph-set', (c) {
    final bare =
        GlyphSet.of('bare', GlyphSetPaint.stroke, markup: const {}) ??
        fail('a set that states neither box nor width is refused');
    expectAgrees({
      'strokeWidth': bare.strokeWidth,
      'viewBox': bare.viewBox,
    }, c.fixture.constants);
    final set = _declared(c.inputMap);
    expectAgrees({
      'paint': set?.paint.name,
      'refused': set == null,
      'strokeWidth': set?.strokeWidth,
      'viewBox': set?.viewBox,
    }, c.expect);
  });

  conformance('geo.icons.glyph-set-chain', (c) {
    expect(c.fixture.constants, isNull);
    final sets = [
      for (final written in c.inputMap['sets'] as List<Object?>)
        _declared(_map(written, 'a set')) ?? fail('a chained set is refused'),
    ];
    final chain = GlyphSet.chaining(sets);
    if (chain == null) {
      expectAgrees({
        'glyphs': const <Object?>[],
        'names': const <Object?>[],
        'paint': null,
        'refused': true,
        'strokeWidth': null,
        'viewBox': null,
      }, c.expect);
      return;
    }
    expectAgrees({
      'glyphs': [
        for (final glyph in _texts(c.inputMap['asked']))
          {'glyph': glyph, 'markup': chain.markup[glyph]},
      ],
      // A Dart string compares by UTF-16 code unit, the order the fixture
      // lists the names in.
      'names': chain.markup.keys.toList()..sort(),
      'paint': chain.paint.name,
      'refused': false,
      'strokeWidth': chain.strokeWidth,
      'viewBox': chain.viewBox,
    }, c.expect);
  });
}

Map<String, Object?> _map(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object'),
};

List<String> _texts(Object? json) => [
  for (final item in json as List<Object?>)
    item is String ? item : fail('a list holds a value that is no string'),
];

/// A stroke set holding [held] and no other glyph.
GlyphSet _holding(List<String> held) =>
    GlyphSet.of(
      'held',
      GlyphSetPaint.stroke,
      markup: {for (final glyph in held) glyph: '<path d="M0 0h1"/>'},
    ) ??
    fail('a set holding the case\'s glyphs is refused');

/// The paint a fixture writes, or `null` for one no set paints in.
GlyphSetPaint? _paint(Object? written) =>
    written is String ? GlyphSetPaint.values.asNameMap()[written] : null;

/// The set a fixture declares as `geo.icons.glyph-set` declares one, or
/// `null` where it is refused, a paint the closed `GlyphSetPaint` does not
/// hold refused by the type before any set is built.
GlyphSet? _declared(Map<String, Object?> written) {
  final paint = _paint(written['paint']);
  if (paint == null) return null;
  final markup = written['markup'] as Map<String, Object?>? ?? const {};
  return GlyphSet.of(
    written['name'] as String,
    paint,
    strokeWidth: (written['strokeWidth'] as num? ?? 2).toDouble(),
    viewBox: (written['viewBox'] as num? ?? 24).toDouble(),
    markup: {
      for (final MapEntry(:key, :value) in markup.entries) key: value as String,
    },
  );
}

Map<String, Object?> _writtenShape(GlyphShape shape) => {
  'attributes': shape.attributes,
  'tag': shape.tag,
};

GlyphShape _shape(Object? json) {
  final written = _map(json, 'a shape');
  return GlyphShape(
    tag: written['tag'] as String,
    attributes: {
      for (final MapEntry(:key, :value) in _map(
        written['attributes'],
        'attributes',
      ).entries)
        key: value as String,
    },
  );
}

Map<String, Object?> _writtenPaint(ShapePaint paint) => {
  'fill': paint.isFilled ? 'current' : 'none',
  'fillRule': paint.fillRule.id,
  'lineCap': paint.lineCap.id,
  'lineJoin': paint.lineJoin.id,
  'miterLimit': paint.miterLimit,
  'stroke': paint.isStroked ? 'current' : 'none',
  'strokeWidth': paint.strokeWidth,
};

Map<String, Object?>? _glyph(String? name) =>
    name == null ? null : {'glyph': name};

Map<String, Object?>? _badge(
  Map<String, Object?> input,
  GlyphSet set,
  String surface,
) {
  final badge = switch (surface) {
    'badge-cell' => BadgeSurface.cell,
    'badge-stack' => BadgeSurface.stack,
    'badge-labelled' => BadgeSurface.labelled,
    _ => fail('`$surface` is no surface a glyph stands on'),
  };
  final glyph = amenityGlyph(
    rest_schema.WaypointAmenity(input['amenity'] as String),
  );
  if (set.markup.containsKey(glyph)) return {'glyph': glyph};
  final text = badgeFallback(input['name'] as String, badge);
  return text == null ? null : {'text': text};
}
