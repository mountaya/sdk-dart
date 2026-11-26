import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  conformance('geo.style.segment-colors', (c) {
    expectAgrees({
      'defaultSegmentColor': defaultSegmentColor,
      'livelyPalette': livelyPalette,
    }, c.fixture.constants);
    final input = c.inputMap;
    if (input['count'] case final int count) {
      final reserved = _texts(input['reserved']);
      expectAgrees(
        input.containsKey('palette')
            ? assignDistinctColors(
                count,
                reserved,
                palette: _texts(input['palette']),
              )
            : assignDistinctColors(count, reserved),
        c.expect,
      );
      return;
    }
    final index = input['index'] as num;
    final color = input.containsKey('palette')
        ? segmentColorAt(index, palette: _texts(input['palette']))
        : segmentColorAt(index);
    expectAgrees(color, c.expect);
  });

  conformance('geo.style.label-language', (c) {
    expectAgrees({
      'fallback': labelLanguage(null),
      'languages': labelLanguages,
    }, c.fixture.constants);
    expectAgrees(labelLanguage(c.inputMap['tag'] as String?), c.expect);
  });

  conformance('geo.style.label-relabel', (c) {
    expect(c.fixture.constants, isNull);
    expectAgrees(
      relabelTextField(
        c.inputMap['textField'],
        rest_schema.Language(c.inputMap['language'] as String),
      ),
      c.expect,
    );
  });

  conformance('geo.style.map-paint', (c) {
    expectAgrees({
      'paint': _writtenPaint(MapPaint.standard),
    }, c.fixture.constants);
    expectAgrees(_writtenPaint(_patched(c.inputMap['patch'])), c.expect);
  });

  conformance('geo.style.itinerary-stroke', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final stroke = switch (input['kind']) {
      'line' => ItineraryStroke.line(_color(input)),
      'dashed' => ItineraryStroke.dashed(_color(input)),
      'casing' when input.containsKey('color') => fail(
        "a casing takes no colour of its caller's",
      ),
      'casing' => const ItineraryStroke.casing(),
      final kind => fail('`$kind` is no stroke'),
    };
    final style = itineraryStrokeStyle(stroke, paint: _patched(input['paint']));
    expectAgrees({
      if (input.containsKey('filter')) 'filter': input['filter'],
      'id': input['id'],
      'layout': style.layout,
      'paint': style.paint,
      'source': input['source'],
      if (input['sourceLayer'] case final String layer) 'source-layer': layer,
      'type': 'line',
    }, c.expect);
  });

  conformance('geo.style.theme-tokens', (c) {
    expect(c.fixture.constants, isNull);
    final input = c.inputMap;
    final scheme =
        ThemeScheme.values.asNameMap()[input['scheme']] ??
        fail("the case's `scheme` is neither light nor dark");
    final overrides = input['overrides'] as Map<String, Object?>;
    final name = input['token'] as String;
    final standard = ElementTokens.standard;
    // A consumer states a token whole, a token of its value alone, which
    // stands in both schemes.
    final Object? value;
    if (overrides[name] case final Object stated?) {
      value = themeTokenValue(ThemeToken(light: stated), scheme);
    } else if (standard.colorNamed(name) case final token?) {
      value = _writtenColor(themeTokenValue(token, scheme));
    } else if (standard.shadowNamed(name) case final token?) {
      value = [
        for (final color in themeTokenValue(token, scheme))
          _writtenColor(color),
      ];
    } else if (standard.dashNamed(name) case final token?) {
      value = themeTokenValue(token, scheme);
    } else {
      fail('the tokens hold no `$name`');
    }
    expectAgrees(value, c.expect);
  });
}

List<String> _texts(Object? json) => [
  for (final item in json as List<Object?>)
    item is String ? item : fail('a list holds a value that is no string'),
];

Map<String, Object?> _map(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object'),
};

Object _color(Map<String, Object?> input) =>
    input['color'] ?? fail('a line or a dashed stroke states no `color`');

Map<String, Object?> _writtenColor(HexColor color) => {
  'hex': color.hex,
  if (color.opacity != 1) 'opacity': color.opacity,
};

/// [paint] as a fixture writes one.
Map<String, Object?> _writtenPaint(MapPaint paint) => {
  'itinerary': {
    'casingColor': paint.itinerary.casingColor,
    'casingOpacity': paint.itinerary.casingOpacity,
    'casingWidthStops': paint.itinerary.casingWidthStops,
    'dashArray': paint.itinerary.dashArray,
    'dashedOpacity': paint.itinerary.dashedOpacity,
    'lineWidthStops': paint.itinerary.lineWidthStops,
  },
  'layerRanks': paint.layerRanks,
  'segments': {
    'defaultColor': paint.segments.defaultColor,
    'palette': paint.segments.palette,
  },
};

/// The paint [patch] resolves to: [MapPaint.standard] with each member the
/// patch states set on a copy through the paint's own `copyWith`, as a consumer
/// restyles a map, or the standard paint where the case states none.
///
/// A member written null is set on nothing, the shipped value standing, and a
/// member the paint holds no place for fails the case.
MapPaint _patched(Object? patch) {
  final paint = MapPaint.standard;
  if (patch == null) return paint;
  var itinerary = paint.itinerary;
  var ranks = paint.layerRanks;
  var segments = paint.segments;
  for (final MapEntry(:key, :value) in _map(patch, 'patch').entries) {
    if (value == null) continue;
    final members = _map(value, key);
    for (final MapEntry(key: member, value: written) in members.entries) {
      if (written == null) continue;
      switch ((key, member)) {
        case ('itinerary', 'casingColor'):
          itinerary = itinerary.copyWith(casingColor: written as String);
        case ('itinerary', 'casingOpacity'):
          itinerary = itinerary.copyWith(
            casingOpacity: (written as num).toDouble(),
          );
        case ('itinerary', 'casingWidthStops'):
          itinerary = itinerary.copyWith(casingWidthStops: _numbers(written));
        case ('itinerary', 'dashArray'):
          itinerary = itinerary.copyWith(dashArray: _numbers(written));
        case ('itinerary', 'dashedOpacity'):
          itinerary = itinerary.copyWith(
            dashedOpacity: (written as num).toDouble(),
          );
        case ('itinerary', 'lineWidthStops'):
          itinerary = itinerary.copyWith(lineWidthStops: _numbers(written));
        case ('layerRanks', final String band):
          ranks = {...ranks, band: written as int};
        case ('segments', 'defaultColor'):
          segments = segments.copyWith(defaultColor: written as String);
        case ('segments', 'palette'):
          segments = segments.copyWith(palette: _texts(written));
        default:
          fail('a paint holds no member `$key.$member`');
      }
    }
  }
  return paint.copyWith(
    itinerary: itinerary,
    layerRanks: ranks,
    segments: segments,
  );
}

List<double> _numbers(Object? json) => [
  for (final item in json as List<Object?>) (item as num).toDouble(),
];
