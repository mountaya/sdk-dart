/// What a map draws for the result a reader picked from a search, run
/// through the published libraries alone.
///
/// `map.search.result-highlight` proves searchHighlightLayers through
/// `MapEngine.setSearchHighlight`.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.search.result-highlight', (c) {
    expectAgrees(c.fixture.constants, _style());
    final input = c.inputMap;
    final drawn = _drawn(
      _highlight(objectOf(input['payload'])),
      HexColor(hex: textOf(input['accent'])),
      hasPointGlyph: input['hasPointGlyph'] == true,
    );
    expectAgrees(drawn.json, c.expect);
  });
}

/// What a highlight drew: its one source and its layers.
final class _Drawn {
  _Drawn(this.source, this.layers);

  final MapSource source;
  final List<MapLayer> layers;

  Map<String, Object?> get json => {
    'layers': [for (final layer in layers) layer.toStyleJson()],
    'rank': layers.firstOrNull?.rank,
    'sources': {
      source.id: {'data': source.data?.toJson(), 'type': 'geojson'},
    },
  };

  MapLayer layer(String role) => layers.firstWhere(
    (layer) => layer.id == '${source.id}-$role',
    orElse: () => fail('the map drew no `$role` layer'),
  );
}

/// What a map draws for [highlight] in [accent], its glyph set holding a
/// point where [hasPointGlyph].
_Drawn _drawn(
  SearchHighlight highlight,
  HexColor accent, {
  required bool hasPointGlyph,
}) {
  final map = MapEngine(
    mapClient(),
    glyphs: _glyphs(hasPointGlyph: hasPointGlyph),
    geolocation: const InertGeolocation(),
  )..setSearchHighlight(highlight, accent: accent);
  final state = map.state;
  if (state.sources.length != 1) fail('the map drew ${state.sources}');
  final [source] = state.sources;
  final layers = [
    for (final layer in state.layers)
      if (layer.source == source.id) layer,
  ];
  if (layers.length != state.layers.length ||
      {for (final layer in layers) layer.rank}.length != 1) {
    fail('the map drew layers apart from its source or its band');
  }
  map.close();
  return _Drawn(source, layers);
}

/// The bundled marker set, or the same set without its point.
GlyphSet _glyphs({required bool hasPointGlyph}) {
  const marker = GlyphSet.marker;
  if (hasPointGlyph) return marker;
  return GlyphSet.of(
        'markers-without-point',
        marker.paint,
        strokeWidth: marker.strokeWidth,
        viewBox: marker.viewBox,
        markup: {...marker.markup}..remove('point'),
      ) ??
      fail('the marker set without its point cannot be drawn');
}

/// The constants the highlight draws with, read off what the map draws.
Map<String, Object?> _style() {
  const accent = HexColor(hex: '#1c7ed6');
  final line = _drawn(
    const SearchWayHighlight(
      anchor: [6.85, 45.82],
      coordinates: [
        [6.8, 45.8],
        [6.9, 45.85],
      ],
    ),
    accent,
    hasPointGlyph: true,
  );
  final extent = _drawn(
    const SearchWayHighlight(anchor: [6.5, 45.5], bounds: [6, 45, 7, 46]),
    accent,
    hasPointGlyph: true,
  );
  final place = _drawn(
    const SearchPlaceHighlight([6.86, 45.83]),
    accent,
    hasPointGlyph: true,
  );
  final fallback = _drawn(
    const SearchPlaceHighlight([6.86, 45.83]),
    accent,
    hasPointGlyph: false,
  );
  String glyph(_Drawn drawn) {
    final image = textOf(drawn.layer('place').layout['icon-image']);
    // `poi-icon-`, the glyph, a hyphen and six hexadecimal digits.
    return image.substring('poi-icon-'.length, image.length - 7);
  }

  final halo = line.layer('halo');
  final casing = line.layer('casing');
  final ends = line.layer('endpoints');
  return {
    'casing': {
      'color': casing.paint['line-color'],
      'width': casing.paint['line-width'],
    },
    'ends': {
      'radius': ends.paint['circle-radius'],
      'strokeWidth': ends.paint['circle-stroke-width'],
    },
    'extent': {
      'dash': extent.layer('bounds').paint['line-dasharray'],
      'fillOpacity': extent.layer('bounds-fill').paint['fill-opacity'],
      'width': extent.layer('bounds').paint['line-width'],
    },
    'halo': {
      'blur': halo.paint['line-blur'],
      'opacity': halo.paint['line-opacity'],
      'width': halo.paint['line-width'],
    },
    'line': {'width': line.layer('line').paint['line-width']},
    'pin': {'iconSize': place.layer('place').layout['icon-size']},
    'placeFallbackGlyph': glyph(fallback),
    'placeGlyph': glyph(place),
    'rank': place.layers.firstOrNull?.rank,
    'sourceId': place.source.id,
  };
}

/// The picked result [written] states.
SearchHighlight _highlight(Map<String, Object?> written) {
  List<double>? numbers(String key) =>
      written[key] == null ? null : numbersOf(written[key]);
  List<double> point(String key) =>
      numbers(key) ?? fail('the payload has no `$key`');
  return switch (textOf(written['kind'])) {
    'place' => SearchPlaceHighlight(point('point')),
    'poi' => SearchPoiHighlight(
      point: point('point'),
      category: switch (written['category']) {
        final String category => data_schema.POICategory(category),
        _ => null,
      },
    ),
    'way' => SearchWayHighlight(
      anchor: point('anchor'),
      bounds: numbers('bounds'),
      coordinates: written['coordinates'] == null
          ? null
          : [
              for (final item in listOf(written['coordinates']))
                numbersOf(item),
            ],
    ),
    final other => fail('`$other` is no kind of picked result'),
  };
}
