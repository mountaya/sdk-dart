/// The engine's own capabilities, run through the published libraries alone.
///
/// `map.engine.patch` proves statedMembers through `MapEngine.editLayer`.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.engine.patch', (c) {
    // A map draws a layer whose paint is the case's `held`; the patch states
    // each member of `patch`, and the members listed `unstated` are never
    // assigned, which is how a Dart caller forwards one it has no value for.
    // Where the case says the layer is not `drawn`, the patch names a layer
    // the map does not draw, and the refusal's kind is answered, the map
    // held to be left as it was.
    final input = c.inputMap;
    final drawn = switch (input['drawn']) {
      null => true,
      final bool flag => flag,
      final other => fail('`drawn` is a flag, not $other'),
    };
    final held = objectOf(input['held']);
    final patch = MapPatch();
    for (final MapEntry(:key, :value) in objectOf(input['patch']).entries) {
      patch[key] = value;
    }
    // Each member `spelled` states is its value written as JSON text, read
    // with the JSON reader the map's own values are read with.
    final spelled = input['spelled'];
    if (spelled != null) {
      for (final MapEntry(:key, :value) in objectOf(spelled).entries) {
        patch[key] = jsonDecode(textOf(value));
      }
    }
    for (final name in textsOf(input['unstated'] ?? const <Object?>[])) {
      if (patch.states(name)) fail('`$name` is both stated and unstated');
    }
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    map.addLayer(
      MapLayer(
        id: 'held',
        type: tile_schema.TileLayerType.line,
        source: 'held',
        rank: LayerRank.itineraryLine.rank,
        paint: held,
      ),
    );
    final before = map.state;
    try {
      map.editLayer(drawn ? 'held' : 'not-drawn', paint: patch);
    } on MapException catch (refusal) {
      final [layer] = map.state.layers;
      map.close();
      expectAgrees(layer.paint, held, reason: 'a refused patch moved the map');
      expectAgrees({'refused': refusal.kind.id}, c.expect);
      return;
    }
    final after = map.state;
    final [layer] = after.layers;
    map.close();
    // A case stating `spelled` expects what the map holds and whether that
    // differs from what it held, as the map compares them.
    expectAgrees(
      spelled == null
          ? layer.paint
          : {'changed': after != before, 'holds': layer.paint},
      c.expect,
    );
  });

  conformance('map.engine.closed', (c) async {
    final input = c.inputMap;
    final exchange = Serving(
      (request) => (
        200,
        envelope({
          'terrainSamples': {
            'samples': [
              {'elevation': 1834},
            ],
          },
        }),
      ),
    );
    final map = MapEngine(
      mapClient(httpClient: exchange),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map)
      ..rendered = [
        QueriedFeature(
          properties: const {},
          geometry: const GeoJsonPoint([6.86, 45.83]),
          layer: 'itinerary-line',
        ),
      ];
    map
      ..addSource(
        MapSource.geoJson(
          id: 'itinerary',
          data: GeoJsonFeatureCollection(const []),
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'itinerary-line',
          type: tile_schema.TileLayerType.line,
          source: 'itinerary',
          rank: LayerRank.itineraryLine.rank,
        ),
      )
      ..setZoomBounds(
        min: const ZoomLimit.zoom(8),
        max: const ZoomLimit.zoom(12),
      )
      ..setLabelLanguage(rest_schema.Language.fr);
    surface.failRequest(
      url: 'https://tiles.test/x',
      status: 402,
      source: 'itinerary',
    );
    final before = <MapEvent>[];
    var ended = false;
    final listeningBefore = map.events().listen(
      before.add,
      onDone: () => ended = true,
    );
    addTearDown(listeningBefore.cancel);
    map.close();
    final endedState = map.state;
    final moves = surface.moves.length;
    final frames = surface.frames.length;
    final sentBefore = exchange.sent.length;
    final told = <MapEvent>[];
    final listeningAfter = map.events().listen(told.add);
    addTearDown(listeningAfter.cancel);
    Object? answer;
    if (input['renderer'] case final String gesture) {
      if (gesture != 'click') fail('no gesture is called `$gesture`');
      surface.tap([1, 2], [6.86, 45.83]);
    } else {
      answer = await _call(
        textOf(input['call']),
        listOf(input['args'] ?? const <Object?>[]),
        map,
      );
    }
    await pumpEventQueue();
    final read = exchange.sent.length > sentBefore;
    final changed =
        map.state != endedState ||
        surface.moves.length != moves ||
        surface.frames.length != frames;
    if (before.isNotEmpty || !ended) {
      fail('a listener from before the close was told $before');
    }
    expectAgrees({
      'answer': answer,
      'changed': changed,
      'read': read,
      'told': [for (final event in told) '$event'],
    }, c.expect);
  });
}

/// Makes the closed map's [call] with its [args], and answers what it answers
/// as the fixtures write it.
Future<Object?> _call(String call, List<Object?> args, MapEngine map) async {
  List<double> position() => numbersOf(args.firstOrNull);
  switch (call) {
    case 'jumpTo':
      final zoom = objectOf(args.firstOrNull)['zoom'];
      map.jump(CameraTarget(zoom: zoom == null ? null : numberOf(zoom)));
      return null;
    case 'zoomIn':
      map.zoomIn();
      return null;
    case 'setConstraints':
      final window = objectOf(objectOf(args.firstOrNull)['zoom']);
      map.setZoomBounds(
        min: ZoomLimit.zoom(numberOf(window['min'])),
        max: ZoomLimit.zoom(numberOf(window['max'])),
      );
      return null;
    case 'setItinerary':
      return {'drawn': await map.setItinerary(textOf(args.firstOrNull))};
    case 'featuresAt':
      return [
        for (final feature in map.featuresAt(position())) feature.toJson(),
      ];
    case 'project':
      return map.project(position());
    case 'unproject':
      return map.unproject(position());
    case 'getZoomLimits':
      return windowJson(map.state.zoomBounds);
    case 'getLanguage':
      return map.state.labelLanguage;
    case 'isAccessRequired':
      return map.state.isAccessRequired;
    case 'elevationAt':
      return map.elevationAt(position());
    case 'destroy':
      map.close();
      return null;
  }
  fail('no call is called `$call`');
}
