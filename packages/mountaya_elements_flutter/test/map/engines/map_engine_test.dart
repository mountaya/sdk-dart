/// A Flutter build reaches no secret key through the barrel, so a test of a
/// map handed one past that barrier names it where it is declared, under a
/// prefix of its own: the analyzer resolves the barrel's conditional export
/// as the Dart VM does and reads the secret key there too.
library;

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/server/server.dart' as server;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/shown_map.dart';
import 'package:mountaya_elements_flutter/src/map/rules/search_highlight_layers.dart'
    show searchHighlightSourceId;
import 'package:mountaya_elements_flutter/src/seams/engines/device_language.dart'
    show withDeviceLanguage;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../conformance/map/map_fixtures.dart';

Mountaya _client() => Mountaya(
  credential: .publishable(
    key: 'pk_test',
    sessionToken: const .value('sess_test'),
  ),
  httpClient: MockClient((_) async => http.Response('{}', 200)),
);

/// A map holding a line layer `route` whose paint is [paint], drawn on a
/// scripted surface, with the states it reports from then on.
(MapEngine, List<MapState>) _routeMap(Map<String, Object?> paint) {
  final client = _client();
  final map = MapEngine(client, geolocation: const InertGeolocation());
  addTearDown(map.close);
  addTearDown(client.close);
  ScriptedMapSurface(map);
  map.addLayer(
    MapLayer(
      id: 'route',
      type: tile_schema.TileLayerType.line,
      source: 'trail',
      rank: LayerRank.itineraryLine.rank,
      paint: paint,
    ),
  );
  final states = <MapState>[];
  final listening = map.subscribe().listen(states.add);
  addTearDown(listening.cancel);
  return (map, states);
}

/// Matches a call that throws a [MapException] of [kind].
Matcher _refusedAs(MapExceptionKind kind) =>
    throwsA(isA<MapException>().having((e) => e.kind, 'kind', kind));

/// The renderer hit-tests a hovering pointer may cost a frame: one, at the position it ended the
/// frame on, over every layer whose features a hover is told of.
///
/// A pointer moves many times a frame and a hit-test is a query of the renderer, so a hit-test per
/// move, or one per hovered layer, multiplies the queries every frame waits on by either.
const int hoverHitTestBudget = 1;

void main() {
  test('a map refuses a client whose session token is a function', () async {
    final client = Mountaya(
      credential: .publishable(
        key: 'pk_test',
        sessionToken: .function(() => 'sess_test'),
      ),
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    expect(() => MapEngine(client), throwsA(isA<ConfigurationException>()));
    await client.close();
  });

  test('a map takes a session token given as a value', () async {
    final client = Mountaya(
      credential: .publishable(
        key: 'pk_test',
        sessionToken: const .value('sess_test'),
      ),
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    final map = MapEngine(client);
    map.close();
    await client.close();
  });

  test('a map refuses a client whose credential is a secret key as it is '
      'built, before any request leaves', () {
    var sent = 0;
    final client = Mountaya(
      credential: server.SecretCredential('sk_test'),
      httpClient: MockClient((_) async {
        sent += 1;
        return http.Response('{}', 200);
      }),
    );
    addTearDown(client.close);
    expect(
      () => MapEngine(client, style: Uri.parse('https://tiles.test/s.json')),
      throwsA(
        isA<ConfigurationException>().having(
          (e) => e.message,
          'message',
          contains('secret key'),
        ),
      ),
    );
    expect(sent, 0);
  });

  test('a map takes a share token', () async {
    final client = Mountaya(
      credential: .share(token: 'share_test'),
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    final map = MapEngine(client);
    map.close();
    await client.close();
  });

  test('a map whose app and client name no language labels in the '
      'device\'s, read through its seam', () {
    final client = _client();
    addTearDown(client.close);
    final map = withDeviceLanguage('fr-CH', () => MapEngine(client));
    addTearDown(map.close);
    expect(map.state.labelLanguage, 'fr');
    // Asking for no language reads the device's again.
    withDeviceLanguage('de', () => map.setLabelLanguage(null));
    expect(map.state.labelLanguage, 'de');
    // A device that names no language labels in English.
    withDeviceLanguage(null, () => map.setLabelLanguage(null));
    expect(map.state.labelLanguage, 'en');
  });

  test('the client\'s language and the app\'s stand over the device\'s', () {
    final client = Mountaya(
      credential: .publishable(
        key: 'pk_test',
        sessionToken: const .value('sess_test'),
      ),
      language: 'it',
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    addTearDown(client.close);
    final (clients, apps) = withDeviceLanguage(
      'fr',
      () => (
        MapEngine(client),
        MapEngine(client, labelLanguage: rest_schema.Language.de),
      ),
    );
    addTearDown(clients.close);
    addTearDown(apps.close);
    expect(clients.state.labelLanguage, 'it');
    expect(apps.state.labelLanguage, 'de');
    withDeviceLanguage('fr', () => apps.setLabelLanguage(null));
    expect(apps.state.labelLanguage, 'it');
  });

  test('what a command names that is not there is refused by its kind', () {
    final client = _client();
    final map = MapEngine(client);
    addTearDown(map.close);
    addTearDown(client.close);
    expect(
      () => map.editLayer('nowhere'),
      throwsA(
        isA<MapException>()
            .having((e) => e.kind, 'kind', MapExceptionKind.layerNotFound)
            .having((e) => e.kind.id, 'id', 'not-found'),
      ),
    );
    expect(
      () => map.editMarker('nowhere', color: '#ff0000'),
      throwsA(
        isA<MapException>().having(
          (e) => e.kind,
          'kind',
          MapExceptionKind.markerNotFound,
        ),
      ),
    );
    expect(
      map.editDirections('nowhere'),
      throwsA(
        isA<MapException>().having(
          (e) => e.kind,
          'kind',
          MapExceptionKind.analysisNotFound,
        ),
      ),
    );
    expect(
      [
        for (final kind in [
          MapExceptionKind.layerNotFound,
          MapExceptionKind.terrainNotFound,
          MapExceptionKind.markerNotFound,
          MapExceptionKind.overlayNotFound,
          MapExceptionKind.analysisNotFound,
        ])
          kind.id,
      ],
      ['not-found', 'not-found', 'not-found', 'not-found', 'not-found'],
    );
  });

  test('a control\'s move eases, and jumps where motion is reduced', () {
    final client = _client();
    final map = MapEngine(client);
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    map
      ..zoomIn()
      ..resetNorth()
      ..easeIntoZoomRange(const ZoomBounds(minZoom: 4, maxZoom: 10))
      ..reducesMotion = true
      ..zoomIn()
      ..zoomOut()
      ..resetNorth()
      ..easeIntoZoomRange(const ZoomBounds(minZoom: 6, maxZoom: 10));
    expect(
      [for (final move in surface.moves) move.motion.kind],
      [
        CameraMotionKind.ease,
        CameraMotionKind.ease,
        CameraMotionKind.ease,
        CameraMotionKind.jump,
        CameraMotionKind.jump,
        CameraMotionKind.jump,
        CameraMotionKind.jump,
      ],
    );
    expect(
      surface.moves.first.motion.duration,
      const Duration(milliseconds: 250),
    );
    expect(surface.moves[1].motion.duration, const Duration(seconds: 1));
    expect(map.state.camera.zoom, 6);
  });

  test('a locate frames its fix at once where motion is reduced', () async {
    final client = _client();
    final map = MapEngine(
      client,
      geolocation: Geolocation.fromFunctions(
        locate: () async => const GeolocationLocated(
          position: [6.86, 45.92],
          accuracyMeters: 20,
        ),
        permission: () async => GeolocationPermission.granted,
      ),
    );
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    await map.locate();
    map.reducesMotion = true;
    await map.locate();
    expect(surface.frames.first.fit.duration, isNull);
    expect(surface.frames.last.fit.duration, Duration.zero);
  });

  test('a map holds the app\'s request rules as it was given them', () {
    final client = _client();
    final rule = MapRequestRule(
      pattern: RegExp(r'^https://tiles\.example\.com/'),
      headers: const {'Authorization': 'Bearer abc'},
    );
    final map = MapEngine(client, requestRules: [rule]);
    addTearDown(map.close);
    addTearDown(client.close);
    expect(map.requestRules, [rule]);
    expect(() => map.requestRules.add(rule), throwsUnsupportedError);
    expect(MapEngine(client).requestRules, isEmpty);
  });

  test('a point query read from the renderer answers what the map drew '
      'there, never the base map', () async {
    final client = _client();
    final map = MapEngine(client);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    map
      ..addSource(
        MapSource.geoJson(
          id: 'trail',
          data: GeoJsonFeatureCollection(const []),
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'route',
          type: tile_schema.TileLayerType.line,
          source: 'trail',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    final route = QueriedFeature(
      properties: const {'name': 'Tour'},
      geometry: const GeoJsonPoint([6.86, 45.83]),
      layer: 'route',
    );
    surface.rendered = [
      route,
      QueriedFeature(
        properties: const {},
        geometry: const GeoJsonPoint([6.86, 45.83]),
        layer: 'base-road',
      ),
    ];
    expect(await map.queryFeaturesAt([400, 300]), [route]);
    expect(surface.queries.last, ['route']);

    map.removeLayer('route');
    final before = surface.queries.length;
    expect(await map.queryFeaturesAt([400, 300]), isEmpty);
    expect(
      surface.queries,
      hasLength(before),
      reason: 'no layer is left to ask about',
    );

    map.close();
    expect(await map.queryFeaturesAt([400, 300]), isEmpty);
  });

  test('a patch keys its members by code unit, so two spellings of one name '
      'are two members', () {
    final (map, _) = _routeMap(const {'line-width': 4});
    map.editLayer(
      'route',
      paint: MapPatch()
        ..['café'] = 1
        ..['café'] = 2,
    );
    expect(map.state.layers.single.paint, {
      'line-width': 4,
      'café': 1,
      'café': 2,
    });
  });

  test('a patch states null as a value and merges onto the layout too', () {
    final (map, _) = _routeMap(const {'line-color': '#ffffff'});
    map.editLayer(
      'route',
      paint: MapPatch()..['line-color'] = null,
      layout: MapPatch()..['line-cap'] = 'round',
    );
    final layer = map.state.layers.single;
    expect(layer.paint, {'line-color': null});
    expect(layer.layout, {'line-cap': 'round'});
  });

  test('a patch of a layer the map does not draw is refused and changes '
      'nothing', () async {
    final (map, states) = _routeMap(const {'line-width': 4});
    final before = map.state;
    expect(
      () => map.editLayer('nowhere', paint: MapPatch()..['line-width'] = 6),
      _refusedAs(MapExceptionKind.layerNotFound),
    );
    await pumpEventQueue();
    expect(map.state, same(before));
    expect(states, isEmpty);
  });

  test('a member written 4.0 over 4 is the number held, so the edit reports '
      'nothing', () async {
    final (map, states) = _routeMap(const {'line-width': 4});
    map.editLayer('route', paint: MapPatch()..['line-width'] = 4.0);
    await pumpEventQueue();
    expect(states, isEmpty);
    map.editLayer('route', paint: MapPatch()..['line-width'] = 4.5);
    await pumpEventQueue();
    expect(states, hasLength(1));
  });

  test('a pan lock that encloses no area is refused as maxBoundsRefused, the '
      'map left as it was', () {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    expect(
      () => map.setMaxBounds([5, 45, 7, 45]),
      throwsA(
        isA<MapException>()
            .having((e) => e.kind, 'kind', MapExceptionKind.maxBoundsRefused)
            .having((e) => e.name, 'name', '[5.0, 45.0, 7.0, 45.0]'),
      ),
    );
    expect(map.state.maxBounds, isNull);
  });

  test('a tap places the waypoint being edited, unrounded and its longitude '
      'read within [-180, 180], and is told to nobody', () async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);

    map.beginWaypointEdit('w1');
    surface.tap([10, 20], [6.123456789123, 45.5]);
    final placed = map.state.waypointEdit?.position ?? const [];
    // Not rounded to 9 decimals, as `sdk-typescript` rounds a tap.
    expect(placed[0], closeTo(6.123456789123, 1e-12));
    expect(placed[1], 45.5);
    surface.tap([10, 20], [190, 45.5]);
    expect(
      map.state.waypointEdit,
      const WaypointEdit(waypointId: 'w1', position: [-170, 45.5]),
    );
    surface.longTap([10, 20], [6.8, 45.8]);

    // An edit of the waypoint already begun goes on as it is.
    map.beginWaypointEdit('w1', position: [6.9, 45.9]);
    expect(map.state.waypointEdit?.position, [-170, 45.5]);
    // One of another begins in its place.
    map.beginWaypointEdit('w2', position: [6.9, 45.9]);
    expect(
      map.state.waypointEdit,
      const WaypointEdit(waypointId: 'w2', position: [6.9, 45.9]),
    );
    // Ending it is one command, which answers the edit as it stands.
    expect(
      map.endWaypointEdit(),
      const WaypointEdit(waypointId: 'w2', position: [6.9, 45.9]),
    );
    expect(map.endWaypointEdit(), isNull);
    await pumpEventQueue();
    expect(events, isEmpty, reason: 'a gesture the edit takes is told nowhere');
  });

  test('a tap while a waypoint is placed is measured through the surface\'s '
      'projection as the map is drawn at that moment', () {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    map
      ..setActiveSegments(const [
        [
          [0, 10],
          [100, 10],
        ],
      ])
      ..beginWaypointEdit('w1');
    // Drawn one degree a pixel, the tap lies 30 pixels off the line.
    surface.tap([50, 40], [50, 40]);
    expect(
      map.state.waypointEdit,
      const WaypointEdit(waypointId: 'w1', position: [50, 10], isSnapped: true),
    );
    // Drawn two pixels a degree, the same place lies 60 pixels off it.
    surface.projection = ScreenProjection(
      point: (position) => [position[0] * 2, position[1] * 2],
      position: (point) => [point[0] / 2, point[1] / 2],
    );
    surface.tap([100, 80], [50, 40]);
    expect(
      map.state.waypointEdit,
      const WaypointEdit(waypointId: 'w1', position: [50, 40]),
    );
    // A map drawn another way hands its own projection.
    map.placeWaypoint([
      50,
      40,
    ], ScreenProjection(point: (position) => position, position: (p) => p));
    expect(map.state.waypointEdit?.isSnapped, isTrue);
  });

  test(
    'a tap carries the topmost marker within 22 logical pixels of it',
    () async {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      addTearDown(map.close);
      addTearDown(client.close);
      // The scripted surface draws a position at its point.
      final surface = ScriptedMapSurface(map);
      final taps = <MapTap>[];
      final listening = map.events().listen((event) {
        if (event is MapEventTap) taps.add(event.tap);
      });
      addTearDown(listening.cancel);
      map
        ..addMarker(const MapMarker(id: 'below', position: [100, 50]))
        ..addMarker(const MapMarker(id: 'above', position: [110, 50]));
      // Both reach the tap: the one pinned last is on top.
      surface.tap([105, 50], [105, 50]);
      // 22 pixels off is within reach, a hair further is not.
      surface.tap([132, 50], [132, 50]);
      surface.tap([132.01, 50], [132.01, 50]);
      await pumpEventQueue();
      expect([for (final tap in taps) tap.marker], ['above', 'above', null]);
    },
  );

  test('a fit that leaves the canvas no room frames nothing, and a box that '
      'names no place is refused', () async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    final before = map.state;
    final states = <MapState>[];
    final listening = map.subscribe().listen(states.add);
    addTearDown(listening.cancel);
    map.fitBounds(const [
      6.8,
      45.8,
      6.9,
      45.9,
    ], const CameraFit(padding: PixelPadding.all(400)));
    await pumpEventQueue();
    expect(surface.frames, hasLength(1));
    expect(states, isEmpty);
    expect(map.state, same(before));
    expect(
      () => map.fitBounds(const [double.nan, 45.8, 6.9, 45.9]),
      _refusedAs(MapExceptionKind.positionRefused),
    );
    expect(surface.frames, hasLength(1));
  });

  test('a fix of no finite accuracy from 0 up is framed on its position '
      'alone', () async {
    for (final accuracy in const [double.nan, double.infinity, -5.0]) {
      final client = _client();
      final map = MapEngine(
        client,
        geolocation: Geolocation.fromFunctions(
          locate: () async => GeolocationLocated(
            position: const [6.86, 45.92],
            accuracyMeters: accuracy,
          ),
          permission: () async => GeolocationPermission.granted,
        ),
      );
      final surface = ScriptedMapSurface(map);
      expect(await map.locate(), [6.86, 45.92]);
      final frame = surface.frames.single;
      expect(frame.bounds, [6.86, 45.92, 6.86, 45.92], reason: '$accuracy');
      expect(frame.fit.maxZoom, locateMaxZoom);
      expect(map.state.camera.zoom, locateMaxZoom);
      map.close();
      await client.close();
    }
  });

  test('a layer of the empty key names no concept', () {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    ScriptedMapSurface(map);
    map.setSpecification(
      tile_schema.TileSpecification.fromJson(
        specificationJson('parkings', const [
          {
            'id': 'parking-fills',
            'key': 'parking',
            'source_layer': 'parking',
            'type': 'fill',
          },
          {
            'id': 'unnamed-lines',
            'key': '',
            'source_layer': 'unnamed',
            'type': 'line',
          },
        ]),
      ),
      'parkings',
    );
    final unnamed = map.state.layers.singleWhere(
      (layer) => layer.id == 'unnamed-lines',
    );
    expect(unnamed.key, isNull);
    expect(map.drawnLayerKeys(), ['parking']);
    expect(map.layerIds(''), isEmpty);
  });

  test('a closed map\'s load answers the catalogue it held, and is refused '
      'as closed where it held none', () async {
    final exchange = Serving(
      (request) => (200, envelope(catalogueJson(classic: const ['snow']))),
    );
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    final held = MapEngine(client, geolocation: const InertGeolocation());
    final catalogue = await held.loadLayers();
    held.close();
    final sent = exchange.sent.length;
    expect(await held.loadLayers(), same(catalogue));
    expect(
      exchange.sent,
      hasLength(sent),
      reason: 'a closed map reads nothing',
    );

    final empty = MapEngine(client, geolocation: const InertGeolocation())
      ..close();
    await expectLater(empty.loadLayers(), _refusedAs(MapExceptionKind.closed));
    expect(exchange.sent, hasLength(sent));
  });

  test('a pin over an overlay the server does not stamp draws nothing anew, '
      'and a closed map takes no pin', () async {
    final exchange = Serving(
      (request) => (200, envelope(catalogueJson(classic: const ['snow']))),
    );
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await map.setOverlay('snow');
    final drawn = map.state;
    final told = <MapState>[];
    final listening = map.subscribe().listen(told.add);
    addTearDown(listening.cancel);
    final pin = DateTime.utc(2026, 3, 14, 9);
    await map.setInstant(pin);
    await pumpEventQueue();
    expect(map.instant, pin);
    expect(map.state.instant, pin, reason: 'the pin a readout reads');
    expect(
      map.state.sources,
      same(drawn.sources),
      reason: 'the server stamps no snow',
    );
    expect(map.state.layers, same(drawn.layers));
    expect(told, [map.state]);
    map.close();
    await map.setInstant(null);
    expect(map.instant, pin, reason: 'a closed map takes no pin');
  });

  test('a result is drawn under analysis, its kind and one count across '
      'every kind, and the points of interest under analysis:pois', () async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    ScriptedMapSurface(map);
    final ids = [
      (await map.addDirectionsResult(const data_schema.DirectionsResult())).id,
      (await map.addPlacesResult(const data_schema.GeocodeResult())).id,
      (await map.addDirectionsResult(const data_schema.DirectionsResult())).id,
    ];
    expect(ids, [
      'analysis:directions:0',
      'analysis:places:1',
      'analysis:directions:2',
    ]);
    await map.setPointsOfInterestResult(const data_schema.PoisResult());
    expect(MapEngine.poisAnalysisId, 'analysis:pois');
    expect(
      map.state.sources.map((source) => source.id),
      containsAll(<String>[
        'mountaya-analysis:directions:0',
        'mountaya-analysis:places:1',
        'mountaya-analysis:pois',
      ]),
    );
  });

  test('a result handed over is drawn asking nothing, and an edit asking '
      'again refuses it, since it holds no input', () async {
    final asked = <Uri>[];
    final client = Mountaya(
      credential: .publishable(
        key: 'pk_test',
        sessionToken: const .value('sess_test'),
      ),
      httpClient: MockClient((request) async {
        if (request.url.host == BaseUrls.standard.data.host) {
          asked.add(request.url);
        }
        return http.Response('{}', 200);
      }),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    ScriptedMapSurface(map);
    const directions = data_schema.DirectionsResult();
    const suggestions = data_schema.SuggestionsResult();
    const isochrones = data_schema.IsochronesResult();
    const places = data_schema.GeocodeResult();
    const pois = data_schema.PoisResult();
    final handles = [
      await map.addDirectionsResult(directions),
      await map.addSuggestionsResult(suggestions, chosen: 1),
      await map.addIsochronesResult(isochrones),
      await map.addPlacesResult(places),
    ];
    expect(await map.setPointsOfInterestResult(pois), same(pois));
    expect(asked, isEmpty);
    expect(
      [for (final handle in handles) handle.id],
      [
        'analysis:directions:0',
        'analysis:suggestions:1',
        'analysis:isochrones:2',
        'analysis:places:3',
      ],
    );
    expect(
      [for (final handle in handles) handle.result],
      [same(directions), same(suggestions), same(isochrones), same(places)],
    );
    expect(
      map.state.sources.map((source) => source.id),
      containsAll(<String>[
        for (final handle in handles) 'mountaya-${handle.id}',
        'mountaya-${MapEngine.poisAnalysisId}',
      ]),
    );
    await expectLater(
      map.editDirections(handles[0].id, patch: (input) => input),
      _refusedAs(MapExceptionKind.noInput),
    );
    await expectLater(
      map.editSuggestions(handles[1].id, patch: (input) => input),
      _refusedAs(MapExceptionKind.noInput),
    );
    await expectLater(
      map.editIsochrones(handles[2].id, patch: (input) => input),
      _refusedAs(MapExceptionKind.noInput),
    );
    await expectLater(
      map.editPlaces(handles[3].id, patch: (input) => input),
      _refusedAs(MapExceptionKind.noInput),
    );
    await expectLater(
      map.editPointsOfInterest(patch: (input) => input),
      _refusedAs(MapExceptionKind.noInput),
    );
    expect(asked, isEmpty);
  });

  test(
    'a highlight handed no accent is drawn in the standard light accent',
    () {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      addTearDown(map.close);
      addTearDown(client.close);
      ScriptedMapSurface(map);
      String pin() => map.state.layers
          .singleWhere((layer) => layer.id == '$searchHighlightSourceId-place')
          .layout['icon-image']
          .toString();
      final light = themeTokenValue(
        ElementTokens.standard.accent,
        ThemeScheme.light,
      ).hex.substring(1).toLowerCase();
      map.setSearchHighlight(const SearchPlaceHighlight([6.86, 45.83]));
      expect(pin(), endsWith('-$light'));
      map.setSearchHighlight(
        const SearchPlaceHighlight([6.86, 45.83]),
        accent: const HexColor(hex: '#E64980'),
      );
      expect(pin(), endsWith('-e64980'));
    },
  );

  test('hot-path budget hover-hit-test: sixty frames of five pointer moves '
      'each over five itinerary layers cost at most hoverHitTestBudget '
      'hit-tests a frame, and none while nothing listens', () async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    addTearDown(client.close);
    final surface = ScriptedMapSurface(map);
    const hovered = [
      'route',
      'route-casing',
      'route-arrows',
      'stops',
      'stop-labels',
    ];
    for (final (id, type, rank) in [
      ('zones', tile_schema.TileLayerType.fill, LayerRank.zone),
      ('route', tile_schema.TileLayerType.line, LayerRank.itineraryLine),
      ('route-casing', tile_schema.TileLayerType.line, LayerRank.itineraryLine),
      (
        'route-arrows',
        tile_schema.TileLayerType.symbol,
        LayerRank.itineraryLine,
      ),
      ('pois', tile_schema.TileLayerType.symbol, LayerRank.poi),
      ('stops', tile_schema.TileLayerType.circle, LayerRank.itineraryPoint),
      (
        'stop-labels',
        tile_schema.TileLayerType.symbol,
        LayerRank.itineraryPoint,
      ),
    ]) {
      map.addLayer(
        MapLayer(id: id, type: type, source: 'trail', rank: rank.rank),
      );
    }
    surface.rendered = [
      QueriedFeature(
        properties: const {'name': 'Tour'},
        geometry: const GeoJsonLineString([
          [6.86, 45.83],
          [6.87, 45.84],
        ]),
        layer: 'route',
      ),
    ];
    final hovers = <MapEventFeatureHover>[];
    final listening = map.events().listen((event) {
      if (event is MapEventFeatureHover) hovers.add(event);
    });

    // A pointer moving five times a frame across the map, sixty frames long.
    List<double> at(int frame, int move) => [
      6.8 + frame * 0.001 + move * 0.0001,
      45.8,
    ];
    final ends = <List<double>>[];
    final asked = <int>[];
    for (var frame = 0; frame < 60; frame += 1) {
      final before = surface.queries.length;
      for (var move = 0; move < 5; move += 1) {
        surface.hover([100 + frame * 5.0 + move, 300], at(frame, move));
      }
      ends.add(at(frame, 4));
      surface.drawFrame();
      asked.add(surface.queries.length - before);
    }
    await Future<void>.delayed(Duration.zero);

    // The control: every frame was told where the pointer ended it, with what was found there,
    // and every hit-test asked about each hovered layer at once and about no other.
    expect([for (final hover in hovers) hover.position], ends);
    expect([
      for (final hover in hovers) hover.features.single.layer,
    ], everyElement('route'));
    expect(surface.queries, everyElement(unorderedEquals(hovered)));
    expect(
      asked,
      everyElement(lessThanOrEqualTo(hoverHitTestBudget)),
      reason: 'hit-tests a frame',
    );

    // Nothing listens any more: the pointer moves and the frames pass, and nothing is asked.
    await listening.cancel();
    final heard = surface.queries.length;
    for (var frame = 0; frame < 60; frame += 1) {
      for (var move = 0; move < 5; move += 1) {
        surface.hover([100 + frame * 5.0 + move, 300], at(frame, move));
      }
      surface.drawFrame();
    }
    expect(surface.queries, hasLength(heard));
  });

  test('the readout states the band of the classic overlay drawn, never '
      'that of a layer drawn above it', () async {
    final exchange = Serving(
      (request) => (
        200,
        envelope(
          catalogueJson(classic: const ['snow'], enrichment: const ['wind']),
        ),
      ),
    );
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    final surface = ScriptedMapSurface(map);
    QueriedFeature band(String layer, double low) => QueriedFeature(
      properties: {'minValue': low, 'maxValue': low + 10},
      geometry: const GeoJsonPoint([6.86, 45.83]),
      layer: layer,
    );
    await map.addEnrichment('wind');
    final enrichment = map.state.layers.last.id;
    surface.rendered = [band(enrichment, 50)];
    map.longTapped([400, 300], [6.86, 45.83]);
    expect(map.state.readout?.bandMin, isNull, reason: 'no classic overlay');

    await map.setOverlay('snow');
    final classic = map.state.layers
        .firstWhere((layer) => layer.id != enrichment)
        .id;
    surface.rendered = [band(enrichment, 50), band(classic, 1)];
    map.longTapped([400, 300], [6.86, 45.83]);
    expect(map.state.readout?.bandMin, 1);
    expect(map.state.readout?.bandMax, 11);
  });

  test('the readout holds the overlay its band was read under, whatever the '
      'map draws after, and the state the pin its moment is read by', () async {
    final exchange = Serving(
      (request) => (200, envelope(catalogueJson(classic: const ['snow']))),
    );
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    ScriptedMapSurface(map);
    map.longTapped([400, 300], [6.86, 45.83]);
    expect(map.state.readout?.overlay, isNull);
    expect(map.state.instant, isNull);

    final pin = DateTime.utc(2026, 3, 14, 6);
    await map.setInstant(pin);
    expect(map.state.instant, pin, reason: 'no classic overlay drawn');

    await map.setOverlay('snow');
    map.longTapped([400, 300], [6.86, 45.83]);
    final opened = map.state.readout;
    expect(opened?.overlay, 'snow');
    expect(opened?.layersManifest, same(map.layersManifest));

    final later = DateTime.utc(2026, 3, 14, 12);
    await map.setInstant(later);
    expect(map.state.instant, later);
    expect(map.instant, later);
    expect(
      map.state.readout,
      same(opened),
      reason: 'the band stays the one read as the readout opened',
    );
    await map.setInstant(null);
    expect(map.state.instant, isNull);
  });

  test("the readout reads a point of interest's category from its subclass, "
      "else its class, and a zone's words as its tile states them", () {
    final map = MapEngine(_client(), geolocation: const InertGeolocation());
    addTearDown(map.close);
    final surface = ScriptedMapSurface(map);
    for (final (id, rank) in [
      ('pois', LayerRank.poi.rank),
      ('zones', LayerRank.zone.rank),
    ]) {
      map
        ..addSource(
          MapSource.geoJson(id: id, data: GeoJsonFeatureCollection(const [])),
        )
        ..addLayer(
          MapLayer(
            id: id,
            type: tile_schema.TileLayerType.circle,
            source: id,
            rank: rank,
          ),
        );
    }
    QueriedFeature poi(Map<String, Object?> properties) => QueriedFeature(
      properties: properties,
      geometry: const GeoJsonPoint([6.86, 45.83]),
      layer: 'pois',
    );
    final zone = QueriedFeature(
      properties: const {
        'name': 'Couloir',
        'description': 'Rockfall',
        'level': 'danger',
        'start_at': 1767225600,
      },
      geometry: const GeoJsonPoint([6.86, 45.83]),
      layer: 'zones',
    );

    surface.rendered = [
      poi(const {
        'name': 'Refuge du Goûter',
        'class': 'lodging',
        'subclass': 'alpine_hut',
      }),
      zone,
    ];
    map.longTapped([400, 300], [6.86, 45.83]);
    final readout = map.state.readout;
    expect(readout?.poi?.name, 'Refuge du Goûter');
    expect(readout?.poi?.category, 'alpine_hut');
    expect(readout?.zone?.name, 'Couloir');
    expect(readout?.zone?.description, 'Rockfall');
    expect(readout?.zone?.level, rest_schema.ZoneLevel.danger);
    expect(readout?.zone?.startAt, 1767225600);
    expect(readout?.zone?.endAt, isNull);

    surface.rendered = [
      poi(const {'name': 'Col', 'class': 'mountain_pass', 'subclass': ''}),
    ];
    map.longTapped([400, 300], [6.86, 45.83]);
    expect(map.state.readout?.poi?.category, 'mountain_pass');
    expect(map.state.readout?.zone, isNull);
  });

  test("the band is the first of the classic overlay's features stating a "
      'bound', () async {
    final exchange = Serving(
      (request) => (200, envelope(catalogueJson(classic: const ['snow']))),
    );
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    final surface = ScriptedMapSurface(map);
    await map.setOverlay('snow');
    final classic = map.state.layers.first.id;
    surface.rendered = [
      QueriedFeature(
        properties: const {'name': 'outline'},
        geometry: const GeoJsonPoint([6.86, 45.83]),
        layer: classic,
      ),
      QueriedFeature(
        properties: const {'maxValue': 40},
        geometry: const GeoJsonPoint([6.86, 45.83]),
        layer: classic,
      ),
      QueriedFeature(
        properties: const {'minValue': 1, 'maxValue': 11},
        geometry: const GeoJsonPoint([6.86, 45.83]),
        layer: classic,
      ),
    ];
    map.longTapped([400, 300], [6.86, 45.83]);
    expect(map.state.readout?.bandMin, isNull);
    expect(map.state.readout?.bandMax, 40);
  });

  test('a zone window is read from numbers alone, cut to the second', () {
    final map = MapEngine(_client(), geolocation: const InertGeolocation());
    addTearDown(map.close);
    final surface = ScriptedMapSurface(map);
    map
      ..addSource(
        MapSource.geoJson(
          id: 'zones',
          data: GeoJsonFeatureCollection(const []),
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'zones',
          type: tile_schema.TileLayerType.fill,
          source: 'zones',
          rank: LayerRank.zone.rank,
        ),
      );
    surface.rendered = [
      QueriedFeature(
        properties: const {
          'name': 'Couloir',
          'level': 'warning',
          'start_at': '1767225600',
          'end_at': 1767229200.9,
        },
        geometry: const GeoJsonPoint([6.86, 45.83]),
        layer: 'zones',
      ),
    ];
    map.longTapped([400, 300], [6.86, 45.83]);
    final zone = map.state.readout?.zone;
    expect(zone?.level, rest_schema.ZoneLevel.warning);
    expect(zone?.startAt, isNull, reason: 'a bound written as text is none');
    expect(zone?.endAt, 1767229200);
  });

  test('a camera move closes the readout: the app\'s, a control\'s, and a '
      'reader\'s gesture as it starts', () {
    final client = _client();
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    ScriptedMapSurface(map);
    final moves = <(String, void Function())>[
      ('fly', () => map.fly(const CameraTarget(center: [7, 46]))),
      ('jump', () => map.jump(const CameraTarget(zoom: 9))),
      ('ease', () => map.ease(const CameraTarget(bearing: 30))),
      ('fitBounds', () => map.fitBounds(const [6, 45, 7, 46])),
      ('zoomIn', map.zoomIn),
      ('zoomOut', map.zoomOut),
      ('resetNorth', map.resetNorth),
      ('gesture', map.gestureMoveStarted),
    ];
    for (final (name, move) in moves) {
      map.longTapped([400, 300], [6.86, 45.83]);
      expect(map.state.readout, isNotNull, reason: name);
      move();
      expect(map.state.readout, isNull, reason: name);
    }
  });

  test('the map reads nothing off its organization but its white label', () {
    final exchange = Serving((request) {
      if (request.url.path == '/v1/organizations/lookup') {
        return (200, envelope(_organizationJson()));
      }
      return (
        200,
        envelope(
          catalogueJson(
            terrains: [
              terrainJson(
                'summer',
                'https://tiles.test/summer/light.json',
                'https://tiles.test/summer/dark.json',
              ),
              terrainJson(
                'winter',
                'https://tiles.test/winter/light.json',
                'https://tiles.test/winter/dark.json',
              ),
            ],
          ),
        ),
      );
    });
    final client = mapClient(httpClient: exchange);
    addTearDown(client.close);
    fakeAsync((async) {
      final map = withDeviceLanguage(
        'en',
        () => MapEngine(client, geolocation: const InertGeolocation()),
      );
      ScriptedMapSurface(map);
      map.loadOrganization().ignore();
      Object? refused;
      unawaited(
        map.setTerrain().then<void>(
          (_) {},
          onError: (Object error) => refused = error,
        ),
      );
      async.flushMicrotasks();
      expect(refused, isNull);
      expect(map.organization?.white_label, isFalse);
      expect(map.state.organizationRead, OrganizationRead.answered);
      // The organization's language, terrain and variant move nothing.
      expect(map.state.labelLanguage, 'en');
      expect(map.state.terrain, 'summer');
      expect(map.state.terrainVariant, tile_schema.TerrainVariant.light);
      withDeviceLanguage('en', () => map.setLabelLanguage(null));
      expect(map.state.labelLanguage, 'en');
      map.close();
    });
  });

  test('a client holding no publishable key loads no organization: the load '
      'answers null, throws nothing, closed or not, and the read stands at no '
      'key', () async {
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 500)),
    );
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    addTearDown(map.close);
    expect(await map.loadOrganization(), isNull);
    expect(map.organization, isNull);
    expect(map.organizationRead, OrganizationRead.noKey);
    expect(map.state.organizationRead, OrganizationRead.noKey);
    // A closed map whose client holds no key answers null too, as both native
    // SDKs' do: the key is read before the closed map is refused.
    map.close();
    expect(await map.loadOrganization(), isNull);
    expect(map.organization, isNull);
  });

  test("the engine's organizationRead is its state's, as the read moves", () {
    final exchange = Serving((request) {
      if (request.url.path == '/v1/organizations/lookup') {
        return (200, envelope(_organizationJson()));
      }
      return (404, envelope(const <String, Object?>{}));
    });
    // An origin of its own, so no read another test made answers it.
    final client = mapClient(
      httpClient: exchange,
      baseUrls: BaseUrls(rest: Uri.parse('https://api-engine-read.test')),
    );
    addTearDown(client.close);
    fakeAsync((async) {
      final map = MapEngine(client, geolocation: const InertGeolocation());
      expect(map.organizationRead, OrganizationRead.waiting);
      map.loadOrganization().ignore();
      async.flushMicrotasks();
      expect(map.organizationRead, OrganizationRead.answered);
      expect(map.organizationRead, map.state.organizationRead);
      map.close();
    });
  });

  test('the view tells the engine where it laid the map out, each change '
      'once, and nothing once the map is closed', () async {
    final client = _client();
    addTearDown(client.close);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final told = <ShownMap?>[];
    final listening = map.shownMapChanges.listen(told.add);
    addTearDown(listening.cancel);
    const placed = ShownMap(
      left: 0,
      top: 120,
      width: 400,
      height: 300,
      safeArea: PixelPadding(top: 0, right: 0, bottom: 34, left: 0),
    );
    expect(map.shownMap, isNull);
    map
      ..shown(placed)
      ..shown(placed);
    expect(map.shownMap, placed);
    map.shown(null);
    await pumpEventQueue();
    expect(told, [placed, null]);

    map
      ..shown(placed)
      ..close();
    expect(map.shownMap, isNull);
    map.shown(placed);
    expect(map.shownMap, isNull);
  });
}

/// An organization whose embed defaults differ from the SDK's in every
/// setting a map once read: French, the `winter` terrain in its dark
/// variant, imperial units, no navigation or preferences control, the
/// overlay time offered, and a colour scale of its own.
Map<String, Object?> _organizationJson() => {
  'awaiting_agreement': false,
  'created_at': '2026-03-14T09:26:53Z',
  'etag': 'organization',
  'id': 'org_1',
  'name': 'Refuges',
  'settings': {
    'default_props': {
      'preferred_language': 'fr',
      'preferred_theme': 'dark',
      'preferred_unit_length': 'imperial',
      'preferred_unit_pace': 'per-distance',
      'preferred_unit_slope': 'percentage',
      'preferred_unit_temperature': 'fahrenheit',
      'segments_color': '#bc4a51',
      'terrain': 'winter',
      'terrain_variant': 'dark',
      'with_access_restrictions': true,
      'with_collection_itineraries': true,
      'with_collection_zones': true,
      'with_directions_control': false,
      'with_download_control': false,
      'with_navigation_control': false,
      'with_overlays': <Object?>[],
      'with_overlays_control': true,
      'with_preferences_control': false,
      'with_profile_analysis': true,
      'with_profile_characteristics': true,
      'with_profile_elevation': true,
      'with_profile_pace_control': true,
      'with_streetview_control': false,
      'with_terrains': <Object?>[],
    },
    'etag': 'settings',
    'safety_rules': {
      'boundaries': <Object?>[],
      'domains': <Object?>[],
      'require_session_token': false,
      'with_collection_itineraries': true,
      'with_collection_zones': true,
      'with_overlays': <Object?>[],
      'with_overlays_control': true,
      'with_profile_analysis': true,
      'with_profile_elevation': true,
      'zoom_max': 22,
      'zoom_min': 0,
    },
    'theme': {
      'colors': {
        'ui': [for (var stop = 0; stop < 10; stop += 1) '#2c40dc'],
      },
    },
  },
  'updated_at': '2026-03-14T09:26:53Z',
  'white_label': false,
};
