/// The point queries' capabilities, run through the published libraries
/// alone, the engine drawing on the scripted surface.
///
/// `map.query.layers` proves queryLayerIds through `MapEngine.featuresAt` and
/// its siblings.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.query.layers', (c) {
    expectAgrees(c.fixture.constants?['bands'], {
      'itineraryLine': LayerRank.itineraryLine.rank,
      'itineraryPoint': LayerRank.itineraryPoint.rank,
      'poi': LayerRank.poi.rank,
      'zone': LayerRank.zone.rank,
    });
    final input = c.inputMap;
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    placeLayers(input, map);
    surface.liveLayers = textsOf(input['live']);
    Object? asked(List<QueriedFeature> Function(List<double>) query) {
      final before = surface.queries.length;
      if (query(const [0, 0]).isNotEmpty) fail('a query found a feature');
      return surface.queries.length > before ? surface.queries.last : null;
    }

    final answer = {
      'features': asked(map.featuresAt),
      'itineraries': asked(map.itinerariesAt),
      'pois': asked(map.poisAt),
      'zones': asked(map.zonesAt),
    };
    map.close();
    expectAgrees(answer, c.expect);
  });

  conformance('map.query.feature-shape', (c) {
    final rendered = featuresOf(c.inputMap, 'rendered');
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    for (final layer in {for (final feature in rendered) feature.layer}) {
      map.addLayer(
        MapLayer(
          id: layer,
          type: tile_schema.TileLayerType.line,
          source: 'placed',
          rank: LayerRank.overlay.rank,
        ),
      );
    }
    surface.rendered = rendered;
    final found = map.featuresAt(const [0, 0]);
    map.close();
    expectAgrees([for (final feature in found) featureJson(feature)], c.expect);
  });

  conformance('map.query.elevation-at', (c) async {
    final input = c.inputMap;
    final exchange = Serving(
      (request) => (200, envelope({'terrainSamples': input['answer']})),
    );
    final map = MapEngine(
      mapClient(httpClient: exchange),
      geolocation: const InertGeolocation(),
    );
    final elevation = await map.elevationAt(numbersOf(input['lngLat']));
    map.close();
    if (exchange.sent.isEmpty) fail('the map asked the Data API nothing');
    final sent = exchange.sent.last;
    expectAgrees({
      'asked': {
        'locations': dataInputOf(sent)['locations'],
        'select': _selection(dataDocumentOf(sent), 'terrainSamples'),
      },
      'elevation': elevation,
    }, c.expect);
  });
}

/// The fields a Data API [document] selects under its operation's [field], as
/// the fixtures write a selection: an object per level, `true` for a field
/// selected whole.
///
/// A field's arguments are read past.
Object? _selection(String document, String field) {
  final tokens = <String>[];
  final word = StringBuffer();
  var arguments = 0;
  void flush() {
    if (word.isNotEmpty) {
      tokens.add(word.toString());
      word.clear();
    }
  }

  for (final character in document.split('')) {
    if (character == '(') arguments += 1;
    if (character == ')') {
      arguments -= 1;
      continue;
    }
    if (arguments != 0) continue;
    if (RegExp(r'[A-Za-z0-9_]').hasMatch(character)) {
      word.write(character);
      continue;
    }
    flush();
    if (character == '{' || character == '}') tokens.add(character);
  }
  flush();
  var index = tokens.indexOf('{');
  if (index < 0) fail('the document selects nothing');
  index += 1;
  Map<String, Object?> level() {
    final members = <String, Object?>{};
    String? last;
    while (index < tokens.length) {
      final token = tokens[index];
      index += 1;
      switch (token) {
        case '}':
          return members;
        case '{':
          final name = last ?? fail('a selection opens with no field');
          members[name] = level();
        default:
          members[token] = true;
          last = token;
      }
    }
    fail('a selection is never closed');
  }

  return level()[field] ?? fail('the document selects nothing under $field');
}
