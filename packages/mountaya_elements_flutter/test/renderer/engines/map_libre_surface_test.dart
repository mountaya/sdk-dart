import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show
        AnnotationType,
        CameraPosition,
        GeojsonSourceProperties,
        LatLng,
        MapLibreMapController,
        MapLibrePlatform,
        SourceProperties,
        VectorSourceProperties;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/map/rules/map_credits.dart';
import 'package:mountaya_elements_flutter/src/renderer/contracts/map_target.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/map_libre_surface.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/map_link.dart';
import 'package:mountaya_elements_flutter/src/seams/engines/device_language.dart'
    show withDeviceLanguage;
import 'package:mountaya_elements_flutter/src/seams/engines/map_request_hook.dart';
import 'package:mountaya_elements_flutter/src/seams/pigeon/messages.g.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// `maplibre_gl`'s platform for a map drawn nowhere: it records every call,
/// in order, and answers the style and the queries a test states.
final class _Platform extends MapLibrePlatform {
  final List<String> calls = [];
  final List<Invocation> invocations = [];

  /// The layers each query of the features MapLibre drew asked about, in
  /// order.
  final List<List<String>> queries = [];
  String style = '{"version":8,"sources":{},"layers":[]}';
  List<Object?> Function(List<String> layers) features = (_) => const [];

  /// Whether the native map holds a style that finished loading, as MapLibre
  /// holds none from the moment it is handed a style until that one loads, or
  /// `null`, where every load the test plays is of the style handed last.
  bool? isStyleLoaded;

  @override
  Future<void> setStyle(String styleString) async {
    calls.add('setStyle $styleString');
    if (isStyleLoaded != null) isStyleLoaded = false;
  }

  @override
  Future<String?> getStyle() async => style;

  @override
  Future<List<Object?>> getSourceIds() async {
    if (isStyleLoaded == false) {
      throw PlatformException(code: 'STYLE_NOT_READY');
    }
    return const <Object?>[];
  }

  /// The properties each source was added with last, by its id.
  final Map<String, SourceProperties> sources = {};

  @override
  Future<void> addSource(String sourceId, SourceProperties properties) async {
    calls.add('addSource $sourceId');
    sources[sourceId] = properties;
  }

  @override
  Future<List<dynamic>> queryRenderedFeatures(
    math.Point<double> point,
    List<String> layerIds,
    List<Object>? filter,
  ) async {
    queries.add([...layerIds]);
    return features(layerIds);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = '${invocation.memberName}'.replaceAll(
      RegExp(r'^Symbol\("|"\)$'),
      '',
    );
    invocations.add(invocation);
    final arguments = invocation.positionalArguments;
    final below = invocation.namedArguments[#belowLayerId];
    // A call adding a layer names its source, then the layer; every other
    // call names what it acts on first.
    calls.add(
      [
        name,
        if (arguments.length > 1 && name.endsWith('Layer'))
          arguments[1]
        else if (arguments.isNotEmpty)
          arguments[0],
        if (below != null) 'below $below',
      ].join(' '),
    );
    return switch (name) {
      'moveCamera' || 'animateCamera' => Future<bool?>.value(true),
      'easeCamera' => Future<bool>.value(true),
      'querySourceFeatures' => Future<List<Object?>>.value(const []),
      'updateMapOptions' => Future<CameraPosition?>.value(),
      _ => Future<void>.value(),
    };
  }
}

/// The platform of a map whose queries of the features MapLibre drew each
/// answer once a test completes them.
final class _HeldPlatform extends _Platform {
  /// Each query out, in order.
  final List<Completer<List<Object?>>> reads = [];

  @override
  Future<List<dynamic>> queryRenderedFeatures(
    math.Point<double> point,
    List<String> layerIds,
    List<Object>? filter,
  ) {
    queries.add([...layerIds]);
    final read = Completer<List<Object?>>();
    reads.add(read);
    return read.future;
  }
}

/// The GeoJSON [platform] was last handed for the source [id], or `null`.
Map<Object?, Object?>? _lastGeoJson(_Platform platform, String id) {
  for (final call in platform.invocations.reversed) {
    if (call.memberName == #setGeoJsonSource &&
        call.positionalArguments.first == id) {
      return call.positionalArguments[1] as Map<Object?, Object?>;
    }
  }
  return null;
}

/// How many of the calls [platform] was asked open with [call].
int _count(_Platform platform, String call) =>
    platform.calls.where((made) => made.startsWith(call)).length;

/// The id of the markers' source and layer, the renderer's own.
const String _markers = 'mountaya-renderer-markers';

/// The renderer queries a hovering pointer may cost a frame on a miss, and beyond one per layer
/// it queries on a hit: one, of every layer a hover is told of at once.
///
/// Each query crosses Flutter's message channel to the native map and waits for its answer, so a
/// frame asking once per layer of the style, or once per pointer move, waits on the channel for
/// each. A hit asks each layer it queried alone after the first, since only a query of one layer
/// names the layer that drew what it finds.
const int channelQueriesBudget = 1;

/// The GeoJSON sources a change to one of them may send the renderer again: that one.
///
/// A scrub frame sends the cursor's source alone, the markers' the cursor stands among.
///
/// The renderer parses and tiles again every source it is sent, so a change that sent every
/// source the map draws would pay for all of them on every frame a reader drags or scrubs through.
const int sourcePushesBudget = 1;

/// The drawings a marker pin's look may cost: one, its image shown for every marker of that look.
///
/// A drawing rasterizes the disc, the ring and the glyph anew and hands the native map a PNG
/// through the channel, so a pin drawn per marker or per change pays for it on every frame that
/// moves a marker.
const int pinImagesBudget = 1;

/// The calls [platform] made by [member], from the [from]th on, each naming what it acts on.
List<Object?> _made(_Platform platform, Symbol member, {int from = 0}) => [
  for (final call in platform.invocations.skip(from))
    if (call.memberName == member) call.positionalArguments.first,
];

/// Lets the images the surface paints land: each is painted off the test's clock and handed to
/// the style once it is.
Future<void> _painted(WidgetTester tester) async {
  for (var round = 0; round < 10; round += 1) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

Mountaya _client() => Mountaya(
  credential: Credential.publishable(
    key: 'pk_test_abc',
    sessionToken: const SessionToken.value('sess_abc'),
  ),
  httpClient: MockClient((_) async => http.Response('{}', 404)),
);

MapLibreMapController _controller(_Platform platform) => MapLibreMapController(
  maplibrePlatform: platform,
  annotationOrder: const [],
  annotationConsumeTapEvents: const [AnnotationType.symbol],
);

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The prefix of the request hook's host channels.
const String _host =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestHostApi';

/// The channel the request hook tells what it heard on.
const String _answered =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestFlutterApi.answered';

/// A session source whose snapshot a test moves, as a session engine minting
/// its first token and rotating it does.
final class _Sessions implements SessionTokenSource {
  _Sessions(this.snapshot);

  final StreamController<SessionSnapshot> _changes =
      StreamController<SessionSnapshot>.broadcast(sync: true);

  @override
  SessionSnapshot snapshot;

  @override
  Stream<SessionSnapshot> subscribe() => _changes.stream;

  void move(SessionSnapshot next) {
    snapshot = next;
    _changes.add(next);
  }
}

/// MapLibre's request hook as the plugin's native side holds it, played by a
/// test: it records each set of rules handed over, in [log] beside the map's
/// own calls, and each map letting go, and tells what a test says it heard.
final class _NativeHook {
  _NativeHook(this.log) {
    _handle('setRules', (message) {
      if (isRefusingNext) {
        // A handover that fails otherwise than a channel no native side
        // answers: the rules engine reads it as a hook gone before it landed.
        isRefusingNext = false;
        throw StateError('the native side refused the rules');
      }
      if (message case [
        final int map,
        final int credential,
        final List<Object?> rules,
        final List<Object?> reported,
      ]) {
        final set = (
          rules.cast<MapHeaderRuleMessage>(),
          reported.cast<String>(),
        );
        sets.add(set);
        maps[map] = set;
        credentials[map] = credential;
        log.add('setRules');
      }
    });
    _handle('release', (message) {
      if (message case [final int map]) {
        maps.remove(map);
        log.add('release');
      }
    });
    _handle('releaseAll', (_) {});
  }

  final List<String> log;
  final List<(List<MapHeaderRuleMessage>, List<String>)> sets = [];

  /// Whether the next handover of rules fails, landing nowhere.
  bool isRefusingNext = false;

  /// The rules and reported patterns each map holds, by its number.
  final Map<int, (List<MapHeaderRuleMessage>, List<String>)> maps = {};

  /// The number of the credential each map's rules give, by its number.
  final Map<int, int> credentials = {};

  void _handle(String method, void Function(Object? message) read) =>
      _messenger.setMockDecodedMessageHandler<Object?>(
        BasicMessageChannel<Object?>(
          '$_host.$method',
          MapRequestHostApi.pigeonChannelCodec,
        ),
        (message) async {
          read(message);
          return const <Object?>[];
        },
      );

  /// Tells the maps the hook heard [answers], `(url, status)` each, and lets
  /// what the engines tell of them land: each request sent under the rules of
  /// the map numbered `sentUnder.$1` giving the credential numbered
  /// `sentUnder.$2`, or under no map's rules the hook kept where it is `null`.
  Future<void> hear(
    WidgetTester tester,
    List<(String, int?)> answers, {
    (int, int)? sentUnder,
  }) async {
    await _messenger.handlePlatformMessage(
      _answered,
      MapRequestFlutterApi.pigeonChannelCodec.encodeMessage(<Object?>[
        [
          for (final (url, status) in answers)
            MapAnswerMessage(
              url: url,
              status: status,
              map: sentUnder?.$1,
              credential: sentUnder?.$2,
            ),
        ],
      ]),
      (_) {},
    );
    await _settle(tester);
  }

  /// Tells the maps the hook heard [url] answer 200 with a TileJSON crediting
  /// [attribution], as the native side reads one, and lets it land.
  Future<void> credit(
    WidgetTester tester,
    String url,
    String attribution,
  ) async {
    await _messenger.handlePlatformMessage(
      _answered,
      MapRequestFlutterApi.pigeonChannelCodec.encodeMessage(<Object?>[
        [MapAnswerMessage(url: url, status: 200, attribution: attribution)],
      ]),
      (_) {},
    );
    await _settle(tester);
  }

  void close() {
    for (final method in ['setRules', 'release', 'releaseAll']) {
      _messenger.setMockMessageHandler('$_host.$method', null);
    }
  }
}

/// A map drawn on a surface over [platform], its empty style loaded and the
/// engine's own drawn, with what the native hook was handed.
Future<(MapLibreSurface, _NativeHook)> _drawn(
  WidgetTester tester,
  MapEngine map,
  _Platform platform,
) async {
  final hook = _NativeHook(platform.calls);
  final surface = MapLibreSurface(map, hook: MapRequestHook())
    ..canvas = const Size(800, 600);
  surface.connect(_controller(platform));
  await _settle(tester);
  surface.styleLoaded();
  await _settle(tester);
  if (map.state.style != null) {
    surface.styleLoaded();
    await _settle(tester);
  }
  return (surface, hook);
}

/// A layers catalogue holding one classic overlay, `snow`, which the server
/// stamps, drawing two layers of one vector source from [address].
Map<String, Object?> _stampedCatalogue(String address) {
  Map<String, Object?> none(String slug) => {
    'capabilities': {
      'client': {'timestamp': false},
      'server': {'timestamp': false},
    },
    'content_type': 'application/x-protobuf',
    'id': slug,
    'locales': <String, Object?>{},
    'slug': slug,
    'sources': <Object?>[],
  };
  Map<String, Object?> layer(String id, String type) => {
    'id': id,
    'key': id,
    'layout': null,
    'paint': null,
    'source_layer': 'snow',
    'type': type,
    'zoom_max': 22,
    'zoom_min': 0,
  };
  return {
    'elevation': {
      'id': 'elevation',
      'tile_size': 512,
      'url': 'https://tiles.mountaya.com/elevation.json',
    },
    'itineraries': none('itineraries'),
    'zones': none('zones'),
    'terrains': <Object?>[],
    'overlays': [
      {
        'children': [
          {
            ...none('snow'),
            'capabilities': {
              'client': {'timestamp': false},
              'server': {'timestamp': true},
            },
            'sources': [
              {
                'id': 'snow',
                'layers': [
                  layer('snow-fill', 'fill'),
                  layer('snow-line', 'line'),
                ],
                'tiles': [address],
                'type': 'vector',
                'zoom_max': 22,
                'zoom_min': 0,
              },
            ],
          },
        ],
        'id': 'conditions',
        'locales': <String, Object?>{},
        'slug': 'conditions',
      },
    ],
  };
}

/// The vector source of the zones, its tiles under the Tile API.
MapSource _zones() => MapSource.tiled(
  id: 'zones',
  kind: MapSourceKind.vector,
  tiles: const ['https://tiles.mountaya.com/v1/tiles/zones/{z}/{x}/{y}.pbf'],
  zoom: const ZoomBounds(minZoom: 0, maxZoom: 14),
);

/// What a map the native hook does not hold holds: no rule and no pattern.
const (List<MapHeaderRuleMessage>, List<String>) _none = (
  <MapHeaderRuleMessage>[],
  <String>[],
);

/// Lets the stream, the calls and the next frame land.
Future<void> _settle(WidgetTester tester) async {
  for (var turn = 0; turn < 3; turn += 1) {
    await tester.pump();
  }
}

void main() {
  testWidgets('the request hook holds the rules before the engine\'s style '
      'is asked for', (tester) async {
    final client = _client();
    final map = MapEngine(
      client,
      style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
      geolocation: const InertGeolocation(),
      requestRules: [
        MapRequestRule(
          pattern: RegExp(
            r'^https://tiles\.example\.test/',
            caseSensitive: false,
          ),
          headers: const {'X-Trace': 'on', 'x-api-key': 'pk_app'},
        ),
      ],
    );
    final platform = _Platform();
    final hook = _NativeHook(platform.calls);
    addTearDown(hook.close);
    final surface = MapLibreSurface(map, hook: MapRequestHook())
      ..canvas = const Size(800, 600);
    MapLibreMapController? ready;
    surface
      ..onReady = ((controller) => ready = controller)
      ..connect(_controller(platform));
    await _settle(tester);
    expect(
      platform.calls.where((call) => call.startsWith('setStyle')),
      isEmpty,
    );
    // The empty style the map was built on loads.
    surface.styleLoaded();
    await _settle(tester);
    final rules = platform.calls.indexOf('setRules');
    final style = platform.calls.indexOf(
      'setStyle https://tiles.mountaya.com/styles/topo.json',
    );
    expect(rules, isNonNegative);
    expect(style, greaterThan(rules));
    final (sent, reported) = hook.sets.single;
    const origin = r'^https://tiles\.mountaya\.com(?:[/?#]|$)';
    // The app's rule follows the client's, so its header stands over it, and
    // a pattern matched without regard to case says so inline.
    expect(
      [for (final rule in sent) rule.pattern],
      [origin, r'(?i)^https://tiles\.example\.test/'],
    );
    expect(
      [for (final rule in sent) rule.headers],
      [
        {
          'X-API-Key': 'pk_test_abc',
          'X-Session-Token': 'sess_abc',
          'Accept-Language': '*',
          'X-Mountaya-Client': clientIdentity,
        },
        {'X-Trace': 'on', 'x-api-key': 'pk_app'},
      ],
    );
    // No source of the engine's own is drawn, so no success is reported.
    expect(reported, isEmpty);
    // maplibre_gl's own header slot is never touched.
    expect(
      platform.calls.where((call) => call.startsWith('setCustomHeaders')),
      isEmpty,
    );
    expect(ready, isNull);

    platform.style = jsonEncode({
      'version': 8,
      'sources': {
        'base': {'type': 'vector', 'attribution': '© OpenStreetMap'},
      },
      'layers': [
        {
          'id': 'place-label',
          'type': 'symbol',
          'source': 'base',
          'layout': {'text-field': '{name}'},
        },
      ],
    });
    surface.styleLoaded();
    await _settle(tester);
    expect(ready, isNotNull);
    expect(map.credits, [mountayaCredit, '© OpenStreetMap']);
    // The base map's labels are relabelled in the map's language.
    expect(platform.calls, contains('setLayerProperties place-label'));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('layers are drawn at their rank, under the markers', (
    tester,
  ) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final hook = _NativeHook(platform.calls);
    addTearDown(hook.close);
    final surface = MapLibreSurface(map)..canvas = const Size(800, 600);
    surface.connect(_controller(platform));
    await _settle(tester);
    surface.styleLoaded();
    await _settle(tester);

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
      )
      ..addMarker(const MapMarker(id: 'hut', position: [6.86, 45.83]));
    await _settle(tester);
    map.addLayer(
      MapLayer(
        id: 'zones',
        type: tile_schema.TileLayerType.fill,
        source: 'trail',
        rank: LayerRank.zone.rank,
      ),
    );
    await _settle(tester);
    expect(platform.calls, containsAllInOrder(['addSource trail']));
    // The markers' layer stands on top from the first style, every layer of
    // the engine's drawn under it at its rank.
    expect(
      platform.calls,
      containsAllInOrder([
        'addSymbolLayer mountaya-renderer-markers',
        'addLineLayer route below mountaya-renderer-markers',
        'setGeoJsonSource mountaya-renderer-markers',
        'addFillLayer zones below route',
      ]),
    );
    surface.close();
    map.close();
    unawaited(client.close());
  });

  /// A map drawing three layers of one source, its style loaded, on [platform].
  Future<(MapEngine, MapLibreSurface, Mountaya)> layered(
    WidgetTester tester,
    _Platform platform,
  ) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final hook = _NativeHook(platform.calls);
    addTearDown(hook.close);
    final surface = MapLibreSurface(map)..canvas = const Size(800, 600);
    surface.connect(_controller(platform));
    await _settle(tester);
    surface.styleLoaded();
    await _settle(tester);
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
      )
      ..addLayer(
        MapLayer(
          id: 'zones',
          type: tile_schema.TileLayerType.fill,
          source: 'trail',
          rank: LayerRank.zone.rank,
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'shade',
          type: tile_schema.TileLayerType.fill,
          source: 'trail',
          rank: LayerRank.hillshade.rank,
        ),
      );
    await _settle(tester);
    return (map, surface, client);
  }

  testWidgets("a segment's GeometryCollection reaches MapLibre as the "
      'geometries it holds, one held in another read in turn and the features '
      'around it kept in their order, when its source is added and when it '
      'changes', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    // A segment's geometry as the contract states it, its routed LineString
    // and a MultiPoint of the points it was routed through, here with the line
    // held in a GeometryCollection of its own, between a point and a
    // GeometryCollection holding nothing, which hands nothing.
    const hut = GeoJsonPoint([6.86, 45.83]);
    GeoJsonFeatureCollection segment(double end) => GeoJsonFeatureCollection([
      GeoJsonFeature(geometry: hut, properties: const {}),
      GeoJsonFeature(
        geometry: GeoJsonGeometryCollection([
          GeoJsonGeometryCollection([
            GeoJsonLineString([
              const [6.8, 45.8, 1020],
              [end, 45.9, 1100],
            ]),
          ]),
          GeoJsonMultiPoint([
            const [6.8, 45.8],
            [end, 45.9],
          ]),
        ]),
        properties: const {'color': '#2f80ed'},
      ),
      GeoJsonFeature(
        geometry: const GeoJsonGeometryCollection([]),
        properties: const {},
      ),
    ]);
    List<Object?> laid(double end) => [
      {
        'type': 'Feature',
        'geometry': hut.toJson(),
        'properties': <String, Object?>{},
      },
      {
        'type': 'Feature',
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            [6.8, 45.8, 1020],
            [end, 45.9, 1100],
          ],
        },
        'properties': {'color': '#2f80ed'},
      },
      {
        'type': 'Feature',
        'geometry': {
          'type': 'MultiPoint',
          'coordinates': [
            [6.8, 45.8],
            [end, 45.9],
          ],
        },
        'properties': {'color': '#2f80ed'},
      },
    ];

    map
      ..addSource(MapSource.geoJson(id: 'trail', data: segment(6.9)))
      ..addLayer(
        MapLayer(
          id: 'route',
          type: tile_schema.TileLayerType.line,
          source: 'trail',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    await _settle(tester);
    final added = platform.sources['trail'] as GeojsonSourceProperties?;
    expect((added?.data as Map<Object?, Object?>?)?['features'], laid(6.9));

    map.addSource(MapSource.geoJson(id: 'trail', data: segment(7.0)));
    await _settle(tester);
    expect(_lastGeoJson(platform, 'trail')?['features'], laid(7.0));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('layers edited, hidden, taken off and added again reach '
      'MapLibre as each change asks, and the camera\'s frames between them ask '
      'nothing of a layer', (tester) async {
    final platform = _Platform();
    final (map, surface, client) = await layered(tester, platform);
    // Added in one frame, from the lowest rank up, each beneath the markers and above the last.
    expect(
      platform.calls,
      containsAllInOrder([
        'addFillLayer shade below $_markers',
        'addFillLayer zones below $_markers',
        'addLineLayer route below $_markers',
      ]),
    );

    final from = platform.calls.length;
    for (var frame = 1; frame <= 30; frame += 1) {
      map.jump(CameraTarget(center: [6.86 + frame / 1000, 45.83], zoom: 12));
      await _settle(tester);
    }
    expect(
      platform.calls.skip(from),
      everyElement(startsWith('moveCamera')),
      reason: 'a frame that moves the camera alone asks nothing of a layer',
    );
    expect(platform.calls.skip(from), hasLength(30));

    final edited = platform.calls.length;
    map
      ..editLayer('route', paint: MapPatch()..['line-color'] = '#228be6')
      ..setLayerVisibility('zones', visible: false);
    await _settle(tester);
    map.removeLayer('shade');
    await _settle(tester);
    map.addLayer(
      MapLayer(
        id: 'shade',
        type: tile_schema.TileLayerType.fill,
        source: 'trail',
        rank: LayerRank.hillshade.rank,
      ),
    );
    await _settle(tester);
    expect(platform.calls.skip(edited), [
      'setLayerProperties zones',
      'setLayerProperties route',
      'removeLayer shade',
      'addFillLayer shade below zones',
    ]);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('an overlay the server stamps is built again from its stamped '
      'addresses under the layers drawing from it, each where it stood, and '
      'a base map switched to draws the addresses asked for', (tester) async {
    const address = 'https://tiles.mountaya.com/v1/overlays/snow/{z}/{x}/{y}';
    final client = Mountaya(
      credential: Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ),
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({'data': _stampedCatalogue(address)}),
          200,
          headers: const {'content-type': 'application/json'},
        ),
      ),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map.addLayer(
      MapLayer(
        id: 'route',
        type: tile_schema.TileLayerType.line,
        source: 'snow',
        rank: LayerRank.itineraryLine.rank,
      ),
    );
    await map.setOverlay('snow');
    await _settle(tester);
    List<String>? tilesOf(String id) =>
        (platform.sources[id] as VectorSourceProperties?)?.tiles;
    expect(tilesOf('snow'), [address]);

    final pinned = platform.calls.length;
    await map.setInstant(DateTime.utc(2026, 3, 14, 9));
    await _settle(tester);
    const stamped = '$address?timestamp=2026-03-14T09%3A00%3A00.000Z';
    expect(tilesOf('snow'), [stamped]);
    // MapLibre fixes a source's addresses as it builds it: the layers
    // drawing from it are taken off, the source is built again, and each
    // layer is added back where it stood, beneath the one above it.
    expect(platform.calls.skip(pinned), [
      'removeLayer snow-fill',
      'removeLayer snow-line',
      'removeLayer route',
      'removeSource snow',
      'addSource snow',
      'addFillLayer snow-fill below mountaya-renderer-markers',
      'addLineLayer snow-line below mountaya-renderer-markers',
      'addLineLayer route below mountaya-renderer-markers',
    ]);
    expect(map.state.layers.map((layer) => layer.id), [
      'snow-fill',
      'snow-line',
      'route',
    ], reason: 'the engine draws its layers where they stood');

    // A base map switched to draws the addresses asked for.
    map.setStyle(Uri.parse('https://tiles.mountaya.com/styles/winter.json'));
    await _settle(tester);
    platform.sources.clear();
    surface.styleLoaded();
    await _settle(tester);
    expect(tilesOf('snow'), [stamped]);

    // With none pinned the manifest's own addresses are drawn again.
    await map.setInstant(null);
    await _settle(tester);
    expect(tilesOf('snow'), [address]);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a frame whose state holds the layers the last one drew compares '
      'none of them', (tester) async {
    final platform = _Platform();
    final (map, surface, client) = await layered(tester, platform);
    final compared = surface.layerFrames;
    expect(compared, greaterThan(0), reason: 'the layers were drawn');

    final moved = _count(platform, 'moveCamera');
    for (var frame = 1; frame <= 30; frame += 1) {
      map.jump(CameraTarget(center: [6.86 + frame / 1000, 45.83], zoom: 12));
      await _settle(tester);
    }
    expect(
      _count(platform, 'moveCamera') - moved,
      30,
      reason: 'each frame was drawn',
    );
    expect(surface.layerFrames, compared);

    map.setLayerVisibility('zones', visible: false);
    await _settle(tester);
    expect(surface.layerFrames, compared + 1);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a tap is told with the features each layer drew under it', (
    tester,
  ) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform()
      ..features = (layers) => [
        if (layers.contains('route'))
          {
            'type': 'Feature',
            'id': 7,
            'properties': {'name': 'Tour', 'nested': <String, Object?>{}},
            'geometry': {
              'type': 'Point',
              'coordinates': [6.86, 45.83],
            },
          },
      ];
    final hook = _NativeHook(platform.calls);
    addTearDown(hook.close);
    final surface = MapLibreSurface(map)..canvas = const Size(800, 600);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    surface.connect(_controller(platform));
    await _settle(tester);
    surface.styleLoaded();
    await _settle(tester);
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
      )
      ..addLayer(
        MapLayer(
          id: 'zones',
          type: tile_schema.TileLayerType.fill,
          source: 'trail',
          rank: LayerRank.zone.rank,
        ),
      );
    await _settle(tester);

    surface.tap([400, 300], [6.86, 45.83]);
    await _settle(tester);
    expect(events.whereType<MapEventTap>(), hasLength(1));
    final tapped = events.whereType<MapEventFeatureTap>().single;
    expect(tapped.features.single.layer, 'route');
    expect(tapped.features.single.id, 7);
    expect(tapped.features.single.properties, {'name': 'Tour'});
    // The app's own query at the tap's point answers what the tap found.
    expect(map.featuresAt([400, 300]).single.layer, 'route');
    expect(map.featuresAt([10, 10]), isEmpty);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets(
    'the camera at rest is the engine\'s, projected as MapLibre does',
    (tester) async {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final platform = _Platform();
      final surface = MapLibreSurface(map)..canvas = const Size(800, 600);
      surface.connect(_controller(platform));
      platform.onCameraMovePlatform(
        const CameraPosition(
          target: LatLng(45.83, 6.86),
          zoom: 12,
          bearing: 20,
        ),
      );
      final pose = surface.cameraIdle();
      expect(pose?.zoom, 12);
      expect(map.state.camera.center[0], closeTo(6.86, 1e-9));
      expect(map.state.camera.center[1], closeTo(45.83, 1e-9));
      expect(map.project([6.86, 45.83])[0], closeTo(400, 1e-6));
      expect(map.project([6.86, 45.83])[1], closeTo(300, 1e-6));

      map.fitBounds([6.8, 45.8, 6.9, 45.9]);
      await _settle(tester);
      expect(
        platform.calls.where((call) => call.startsWith('easeCamera')),
        hasLength(1),
      );
      expect(map.state.camera.bearing, 0);
      surface.close();
      map.close();
      unawaited(client.close());
    },
  );

  testWidgets('a refused tile is told with its source, and a tile of it '
      'received ends the refusal', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    map
      ..addSource(_zones())
      ..addLayer(
        MapLayer(
          id: 'zone-fills',
          type: tile_schema.TileLayerType.fill,
          source: 'zones',
          sourceLayer: 'zones',
          rank: LayerRank.zone.rank,
        ),
      );
    await _settle(tester);

    const refused = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';
    await hook.hear(tester, [(refused, 401)]);
    expect(events, [const MapEventAccessRefused(status: 401, url: refused)]);
    expect(map.state.isAccessRequired, isTrue);

    // A tile of the base map names no source, and ends nothing.
    await hook.hear(tester, [
      ('https://tiles.mountaya.com/v1/terrain/3/4/5.pbf', 200),
    ]);
    expect(map.state.isAccessRequired, isTrue);

    // Many tiles of the source in one frame end its refusal once.
    await hook.hear(tester, [
      for (var x = 0; x < 20; x += 1)
        ('https://tiles.mountaya.com/v1/tiles/zones/3/$x/6.pbf', 200),
    ]);
    expect(events.whereType<MapEventAccessRestored>(), hasLength(1));
    expect(map.state.isAccessRequired, isFalse);

    // A sprite refused names no source: it stands past a tile, until a style.
    const sprite = 'https://tiles.mountaya.com/sprites/topo@2x.png';
    await hook.hear(tester, [
      (sprite, 403),
      ('https://tiles.mountaya.com/v1/tiles/zones/3/4/7.pbf', 304),
    ]);
    expect(events.last, const MapEventAccessRefused(status: 403, url: sprite));
    expect(map.state.isAccessRequired, isTrue);

    // Any other failure is an error, a request that reached no answer too.
    events.clear();
    await hook.hear(tester, [
      ('https://tiles.mountaya.com/v1/tiles/zones/9/9/9.pbf', 404),
      ('https://fonts.example.test/0-255.pbf', null),
    ]);
    expect(events, [
      const MapEventFailure(
        url: 'https://tiles.mountaya.com/v1/tiles/zones/9/9/9.pbf',
        status: 404,
      ),
      const MapEventFailure(
        url: 'https://fonts.example.test/0-255.pbf',
        status: null,
      ),
    ]);
    surface.close();
    // A map that let go of the hook hears nothing more.
    await hook.hear(tester, [(refused, 401)]);
    expect(events, hasLength(2));
    map.close();
    unawaited(client.close());
  });

  testWidgets('a storm of refused tiles is one refusal told per tile', (
    tester,
  ) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map
      ..addSource(_zones())
      ..addLayer(
        MapLayer(
          id: 'zone-fills',
          type: tile_schema.TileLayerType.fill,
          source: 'zones',
          sourceLayer: 'zones',
          rank: LayerRank.zone.rank,
        ),
      );
    await _settle(tester);
    final events = <MapEvent>[];
    final states = <MapState>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    final watching = map.subscribe().listen(states.add);
    addTearDown(watching.cancel);
    await hook.hear(tester, [
      for (var x = 0; x < 64; x += 1)
        ('https://tiles.mountaya.com/v1/tiles/zones/6/$x/9.pbf', 401),
    ]);
    expect(events, hasLength(64));
    expect(events.every((event) => event is MapEventAccessRefused), isTrue);
    expect(states, hasLength(1), reason: 'the refusal stands from the first');
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a style that did not arrive gives the map back the one shown', (
    tester,
  ) async {
    final client = _client();
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse(
      'https://tiles.mountaya.com/styles/winter.json?variant=dark',
    );
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    map.setStyle(winter);
    await _settle(tester);
    expect(platform.calls.last, 'setStyle $winter');

    // A failure of another address leaves the style asked for as it is.
    await hook.hear(tester, [
      ('https://tiles.mountaya.com/styles/other.json', 500),
    ]);
    expect(map.state.style, winter);

    await hook.hear(tester, [
      ('https://TILES.mountaya.com:443/styles/winter.json?variant=dark', 404),
    ]);
    await _settle(tester);
    expect(events.last, isA<MapEventFailure>());
    expect(map.state.style, topo);
    expect(platform.calls.last, 'setStyle $topo');
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a point query reads the renderer at any point', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform()
      ..features = (layers) => [
        if (layers.contains('route'))
          {
            'type': 'Feature',
            'id': 'stage-1',
            'properties': {'name': 'Tour'},
            'geometry': {
              'type': 'Point',
              'coordinates': [6.86, 45.83],
            },
          },
      ];
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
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
    await _settle(tester);
    // No gesture was read there, so the answer at once is none.
    expect(map.featuresAt([120, 80]), isEmpty);
    final read = map.queryFeaturesAt([120, 80]);
    await _settle(tester);
    final features = await read;
    expect(features.single.layer, 'route');
    expect(features.single.id, 'stage-1');
    expect(platform.queries.last, ['route']);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a tap asks only about the layers that can draw a feature', (
    tester,
  ) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    var found = false;
    final platform = _Platform()
      ..features = (layers) => [
        if (found)
          {
            'type': 'Feature',
            'properties': <String, Object?>{},
            'geometry': {
              'type': 'Point',
              'coordinates': [6.86, 45.83],
            },
          },
      ];
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map
      ..addSource(
        MapSource.tiled(
          id: 'dem',
          kind: MapSourceKind.raster,
          tiles: const ['https://tiles.mountaya.com/v1/hillshade/{z}/{x}/{y}'],
          zoom: const ZoomBounds(minZoom: 0, maxZoom: 14),
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'shade',
          type: tile_schema.TileLayerType.raster,
          source: 'dem',
          rank: LayerRank.hillshade.rank,
        ),
      )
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
    await _settle(tester);

    // One layer can draw a feature: it is asked about once, alone.
    surface.tap([400, 300], [6.86, 45.83]);
    await _settle(tester);
    expect(platform.queries, [
      ['route'],
    ]);

    // Two can: one query of both finds nothing, and neither is asked alone.
    map.addLayer(
      MapLayer(
        id: 'route-casing',
        type: tile_schema.TileLayerType.line,
        source: 'trail',
        rank: LayerRank.itineraryLine.rank,
      ),
    );
    await _settle(tester);
    platform.queries.clear();
    surface.tap([400, 300], [6.86, 45.83]);
    await _settle(tester);
    expect(platform.queries, [
      ['route', 'route-casing'],
    ]);

    // Where it finds some, each is asked alone to name its layer.
    found = true;
    platform.queries.clear();
    surface.tap([400, 300], [6.86, 45.83]);
    await _settle(tester);
    expect(platform.queries, [
      ['route', 'route-casing'],
      ['route'],
      ['route-casing'],
    ]);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('the images a tile names are read once its tiles arrive, and '
      'not at every idle', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    int sweeps() => platform.calls
        .where((call) => call == 'querySourceFeatures zones')
        .length;
    map
      ..addSource(_zones())
      ..addLayer(
        MapLayer(
          id: 'zone-icons',
          type: tile_schema.TileLayerType.symbol,
          source: 'zones',
          sourceLayer: 'zones',
          rank: LayerRank.zone.rank,
          layout: const {
            'icon-image': ['get', 'icon'],
          },
        ),
      );
    await _settle(tester);
    // The layer drawn reads what is loaded already, once the pause is over.
    expect(sweeps(), 0);
    await tester.pump(const Duration(milliseconds: 300));
    await _settle(tester);
    expect(sweeps(), 1);

    // An idle with no tile received reads nothing, nor does the camera at rest.
    surface.mapIdle();
    surface.cameraIdle();
    await tester.pump(const Duration(seconds: 1));
    expect(sweeps(), 1);

    // Tiles of the source arriving read once, after the last of a burst.
    const tile = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';
    await hook.hear(tester, [(tile, 200)]);
    await tester.pump(const Duration(milliseconds: 200));
    await hook.hear(tester, [(tile, 200)]);
    await tester.pump(const Duration(milliseconds: 200));
    expect(sweeps(), 1);
    await tester.pump(const Duration(milliseconds: 100));
    await _settle(tester);
    expect(sweeps(), 2);

    // The map at idle reads at once where tiles arrived.
    await hook.hear(tester, [(tile, 304)]);
    surface.mapIdle();
    await _settle(tester);
    expect(sweeps(), 3);
    await tester.pump(const Duration(seconds: 1));
    expect(sweeps(), 3);

    // A tile of the base map, or a failure, reads nothing.
    await hook.hear(tester, [
      ('https://tiles.mountaya.com/v1/terrain/3/4/5.pbf', 200),
      (tile, 401),
    ]);
    await tester.pump(const Duration(seconds: 1));
    expect(sweeps(), 3);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a member a patch states as null reaches MapLibre as null, a '
      'layout member beside it, and 4.0 over 4 is no change', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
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
          paint: const {'line-color': '#ffffff', 'line-width': 4},
        ),
      );
    await _settle(tester);
    platform.invocations.clear();
    map.editLayer(
      'route',
      paint: MapPatch()
        ..['line-color'] = null
        ..['line-width'] = 4.0,
      layout: MapPatch()..['line-cap'] = 'round',
    );
    await _settle(tester);
    expect(
      [
        for (final call in platform.invocations)
          if (call.memberName == #setLayerProperties &&
              call.positionalArguments.first == 'route')
            call.positionalArguments[1],
      ],
      [
        {'line-cap': 'round', 'line-color': null},
      ],
    );
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a marker is a pin of the renderer\'s own, out of the engine\'s '
      'layers and drawn again on each style, and a new accent draws every pin '
      'again', (tester) async {
    final client = _client();
    final map = MapEngine(
      client,
      style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map.addMarker(const MapMarker(id: 'hut', position: [6.86, 45.83]));
    await _settle(tester);
    Object? pin() => switch (_lastGeoJson(platform, _markers)) {
      {'features': [{'properties': {'image': final image}}]} => image,
      _ => null,
    };
    final light = themeTokenValue(
      ElementTokens.standard.accent,
      ThemeScheme.light,
    );
    expect(pin(), 'mountaya-renderer-pin-${light.hex}-.');
    expect(map.state.layers, isEmpty, reason: 'a marker takes no rank');

    surface.accent = const HexColor(hex: '#e64980');
    await _settle(tester);
    expect(pin(), 'mountaya-renderer-pin-#e64980-.');

    // A new style holds none of it, and the pins are drawn on it again.
    final added = _count(platform, 'addSource $_markers');
    map.setStyle(Uri.parse('https://tiles.mountaya.com/styles/winter.json'));
    await _settle(tester);
    surface.styleLoaded();
    await _settle(tester);
    expect(_count(platform, 'addSource $_markers'), added + 1);
    expect(
      platform.calls.where((call) => call == 'setLayerProperties $_markers'),
      isEmpty,
      reason: 'the pins are never relabelled',
    );
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a hovering pointer is read once a frame, at the move it ended '
      'the frame on, and told once that read lands', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _HeldPlatform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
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
    platform.onCameraMovePlatform(
      const CameraPosition(target: LatLng(45.83, 6.86), zoom: 12),
    );
    await _settle(tester);
    final hovers = <MapEventFeatureHover>[];
    final listening = map.events().listen((event) {
      if (event is MapEventFeatureHover) hovers.add(event);
    });
    addTearDown(listening.cancel);

    surface
      ..hover([100, 100])
      ..hover([200, 200])
      ..hover([300, 300]);
    await _settle(tester);
    expect(
      platform.reads,
      hasLength(1),
      reason: 'one read for the frame, at the move it ended on',
    );
    expect(hovers, isEmpty, reason: 'nothing is told before it is read');
    // The moves made while a read is out wait for it to land.
    surface
      ..hover([150, 150])
      ..hover([250, 250]);
    await _settle(tester);
    expect(platform.reads, hasLength(1));
    platform.reads.last.complete(const []);
    await _settle(tester);
    expect(
      platform.reads,
      hasLength(2),
      reason: 'the last of them read at the next frame',
    );
    platform.reads.last.complete(const []);
    await _settle(tester);
    expect(
      [for (final hover in hovers) hover.position],
      [
        surface.projection.position([300, 300]),
        surface.projection.position([250, 250]),
      ],
    );

    // A pointer leaving drops a read still out.
    surface.hover([400, 400]);
    await _settle(tester);
    surface.leave([400, 400]);
    platform.reads.last.complete(const []);
    await _settle(tester);
    expect(hovers, hasLength(3));
    expect(hovers.last.features, isEmpty);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a hovering pointer asks MapLibre nothing while nothing listens '
      'to the engine\'s events', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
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
    platform.onCameraMovePlatform(
      const CameraPosition(target: LatLng(45.83, 6.86), zoom: 12),
    );
    await _settle(tester);

    surface
      ..hover([100, 100])
      ..hover([200, 200]);
    await _settle(tester);
    expect(platform.queries, isEmpty);

    final hovers = <MapEventFeatureHover>[];
    final listening = map.events().listen((event) {
      if (event is MapEventFeatureHover) hovers.add(event);
    });
    surface.hover([300, 300]);
    await _settle(tester);
    expect(platform.queries, [
      ['route'],
    ]);
    expect(
      [for (final hover in hovers) hover.position],
      [
        surface.projection.position([300, 300]),
      ],
    );

    // A listener let go of asks for nothing more. The cancel runs in the test's fake zone, where
    // awaiting it would wait on a pump the body is not making.
    unawaited(listening.cancel());
    surface.hover([400, 400]);
    await _settle(tester);
    expect(platform.queries, hasLength(1));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a map whose client names no language labels in the device\'s, '
      'and its requests still ask for no language in particular', (
    tester,
  ) async {
    final client = _client();
    final map = withDeviceLanguage(
      'fr-CH',
      () => MapEngine(
        client,
        style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
        geolocation: const InertGeolocation(),
      ),
    );
    final platform = _Platform()
      ..style = jsonEncode({
        'version': 8,
        'sources': {
          'base': {'type': 'vector'},
        },
        'layers': [
          {
            'id': 'place-label',
            'type': 'symbol',
            'source': 'base',
            'layout': {'text-field': '{name}'},
          },
        ],
      });
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    expect(map.state.labelLanguage, 'fr');
    final (sent, _) = hook.sets.single;
    expect(sent.first.headers['Accept-Language'], '*');
    final relabelled = [
      for (final call in platform.invocations)
        if (call.memberName == #setLayerProperties &&
            call.positionalArguments.first == 'place-label')
          jsonEncode(call.positionalArguments[1]),
    ];
    expect(relabelled, isNotEmpty);
    expect(relabelled.last, contains('name:fr'));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('the base map\'s credits follow the order its layers draw '
      'them, then the map\'s own in the order they were added', (tester) async {
    final client = _client();
    final map = MapEngine(
      client,
      style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform()
      ..style = jsonEncode({
        'version': 8,
        'sources': {
          'a': {'type': 'vector', 'attribution': 'Credit A'},
          'b': {'type': 'vector', 'attribution': 'Credit B'},
        },
        'layers': [
          {'id': 'b-fill', 'type': 'fill', 'source': 'b'},
          {'id': 'a-line', 'type': 'line', 'source': 'a'},
        ],
      });
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    expect(map.credits, [mountayaCredit, 'Credit B', 'Credit A']);
    for (final (id, credit) in const [
      ('own-2', 'Credit Y'),
      ('own-1', 'Credit X'),
    ]) {
      map
        ..addSource(
          MapSource.geoJson(
            id: id,
            data: GeoJsonFeatureCollection(const []),
            attribution: credit,
          ),
        )
        ..addLayer(
          MapLayer(
            id: '$id-line',
            type: tile_schema.TileLayerType.line,
            source: id,
            rank: LayerRank.itineraryLine.rank,
          ),
        );
    }
    expect(map.credits, [
      mountayaCredit,
      'Credit B',
      'Credit A',
      'Credit Y',
      'Credit X',
    ]);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a base map\'s source the style names by its TileJSON and '
      'credits no one is credited by its TileJSON, whichever arrives first, '
      'the style or the TileJSON', (tester) async {
    const osm = '© OpenStreetMap contributors';
    const tileJsons = 'https://tiles.example.test/sources';
    final style = jsonEncode({
      'version': 8,
      'sources': {
        'openmaptiles': {'type': 'vector', 'url': '$tileJsons/osm.json'},
        'satellite': {
          'type': 'raster',
          'url': '$tileJsons/satellite.json',
          'attribution': 'Imagery © Satellite Provider',
        },
        'contours': {'type': 'vector', 'url': '$tileJsons/contours.json'},
      },
      'layers': [
        {'id': 'imagery', 'type': 'raster', 'source': 'satellite'},
        {'id': 'roads', 'type': 'line', 'source': 'openmaptiles'},
        {'id': 'contour-lines', 'type': 'line', 'source': 'contours'},
      ],
    });
    Future<void> heard(_NativeHook hook) async {
      await hook.credit(tester, '$tileJsons/osm.json', osm);
      // A source the style credits keeps the style's credit.
      await hook.credit(tester, '$tileJsons/satellite.json', 'Satellite Inc.');
      // Mountaya's own credit is shown once.
      await hook.credit(tester, '$tileJsons/contours.json', mountayaCredit);
    }

    for (final isStyleFirst in [true, false]) {
      final client = _client();
      final map = MapEngine(
        client,
        style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
        geolocation: const InertGeolocation(),
      );
      final platform = _Platform();
      final hook = _NativeHook(platform.calls);
      final surface = MapLibreSurface(map, hook: MapRequestHook())
        ..canvas = const Size(800, 600);
      surface.connect(_controller(platform));
      await _settle(tester);
      // The empty style the map is built on loads, and the base map is asked
      // for: MapLibre reads each source's TileJSON as it loads it.
      surface.styleLoaded();
      await _settle(tester);
      if (!isStyleFirst) await heard(hook);
      platform.style = style;
      surface.styleLoaded();
      await _settle(tester);
      if (isStyleFirst) await heard(hook);
      expect(
        map.credits,
        unorderedEquals([mountayaCredit, osm, 'Imagery © Satellite Provider']),
        reason: isStyleFirst ? 'the style first' : 'the TileJSONs first',
      );
      expect(map.credits, hasLength(3));
      hook.close();
      surface.close();
      map.close();
      unawaited(client.close());
    }
  });

  testWidgets('a layer the app added by hand is drawn again on the base map '
      'a switch brings in', (tester) async {
    final client = _client();
    final map = MapEngine(
      client,
      style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map
      ..addSource(
        MapSource.geoJson(
          id: 'trail',
          data: GeoJsonFeatureCollection(const []),
        ),
      )
      ..addLayer(
        MapLayer(
          id: 'hand',
          type: tile_schema.TileLayerType.line,
          source: 'trail',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    await _settle(tester);
    final drawn = _count(platform, 'addLineLayer hand');
    expect(drawn, greaterThan(0));
    map.setStyle(Uri.parse('https://tiles.mountaya.com/styles/winter.json'));
    await _settle(tester);
    surface.styleLoaded();
    await _settle(tester);
    expect(_count(platform, 'addLineLayer hand'), greaterThan(drawn));
    expect(map.state.layers.single.id, 'hand');
    map.removeLayer('hand');
    await _settle(tester);
    expect(platform.calls.last, 'removeLayer hand');
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a tap while a waypoint is placed is measured through '
      'MapLibre\'s projection at the camera shown', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    map
      ..setActiveSegments(const [
        [
          [6.8, 45.83],
          [6.92, 45.83],
        ],
      ])
      ..beginWaypointEdit('w1');
    // At zoom 12 a place 0.0036 degrees north of the line is 30 pixels off.
    platform.onCameraMovePlatform(
      const CameraPosition(target: LatLng(45.83, 6.86), zoom: 12),
    );
    surface.tap([400, 270], [6.86, 45.8336]);
    await _settle(tester);
    final snapped = map.state.waypointEdit;
    expect(snapped?.isSnapped, isTrue);
    expect(snapped?.position?[0], closeTo(6.86, 1e-7));
    expect(snapped?.position?[1], closeTo(45.83, 1e-7));
    // At zoom 16 the same place is sixteen times as far, past the magnet.
    platform.onCameraMovePlatform(
      const CameraPosition(target: LatLng(45.83, 6.86), zoom: 16),
    );
    surface.tap([400, 0], [6.86, 45.8336]);
    await _settle(tester);
    final left = map.state.waypointEdit;
    expect(left?.isSnapped, isFalse);
    expect(left?.position?[0], closeTo(6.86, 1e-9));
    expect(left?.position?[1], 45.8336);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('two live maps each hold their own rules, and hear only the '
      'answers they claim', (tester) async {
    final platformA = _Platform();
    final platformB = _Platform();
    final hook = _NativeHook(platformA.calls);
    addTearDown(hook.close);
    final shared = MapRequestHook();
    final clientA = _client();
    final clientB = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      baseUrls: BaseUrls(tiles: Uri.parse('https://tiles.example.test')),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final terrain = Uri.parse(
      'https://tiles.example.test/v1/terrains/alps/light/style.json',
    );
    final mapA = MapEngine(clientA, geolocation: const InertGeolocation())
      ..addSource(_zones());
    final mapB = MapEngine(
      clientB,
      style: terrain,
      geolocation: const InertGeolocation(),
    );
    final surfaceA = MapLibreSurface(mapA, hook: shared)
      ..canvas = const Size(800, 600);
    final surfaceB = MapLibreSurface(mapB, hook: shared)
      ..canvas = const Size(800, 600);
    surfaceA.connect(_controller(platformA));
    await _settle(tester);
    surfaceB.connect(_controller(platformB));
    await _settle(tester);
    for (final surface in [surfaceA, surfaceB]) {
      surface.styleLoaded();
      await _settle(tester);
    }
    surfaceB.styleLoaded();
    await _settle(tester);

    // Each map holds its own credential's rule, anchored to its own client's
    // Tile API origin, and asks to hear its own sources' tiles.
    expect(hook.maps.keys, [1, 2]);
    final (rulesA, reportedA) = hook.maps[1] ?? _none;
    final (rulesB, reportedB) = hook.maps[2] ?? _none;
    expect(rulesA.first.pattern, r'^https://tiles\.mountaya\.com(?:[/?#]|$)');
    expect(rulesA.first.headers['X-API-Key'], 'pk_test_abc');
    expect(rulesB.first.pattern, r'^https://tiles\.example\.test(?:[/?#]|$)');
    expect(rulesB.first.headers['X-Share-Token'], 'share_abc');
    expect(rulesB.first.headers.containsKey('X-API-Key'), isFalse);
    expect(reportedA, [r'^https://tiles\.mountaya\.com/v1/tiles/zones/']);
    expect(reportedB, isEmpty);

    final eventsA = <MapEvent>[];
    final eventsB = <MapEvent>[];
    final listeningA = mapA.events().listen(eventsA.add);
    addTearDown(listeningA.cancel);
    final listeningB = mapB.events().listen(eventsB.add);
    addTearDown(listeningB.cancel);
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';
    const sprite =
        'https://tiles.example.test/v1/terrains/alps/light/sprite@2x.png';
    await hook.hear(tester, [
      (zone, 401),
      (sprite, 404),
      ('https://fonts.example.test/0-255.pbf', null),
    ]);
    expect(eventsA, [const MapEventAccessRefused(status: 401, url: zone)]);
    expect(
      eventsB,
      [const MapEventFailure(url: sprite, status: 404)],
      reason:
          'a map hears none of the other\'s failures, and none no map '
          'claims while two are live',
    );

    // The second map goes: its rules with it, and the first hears what no
    // map claims.
    surfaceB.close();
    await _settle(tester);
    expect(hook.maps.keys, [1]);
    await hook.hear(tester, [('https://fonts.example.test/0-255.pbf', null)]);
    expect(
      eventsA.last,
      const MapEventFailure(
        url: 'https://fonts.example.test/0-255.pbf',
        status: null,
      ),
    );
    expect(eventsB, hasLength(1));

    // The last map goes, and no map holds a rule: no request MapLibre makes
    // from then on is given a credential.
    surfaceA.close();
    await _settle(tester);
    expect(hook.maps, isEmpty);
    mapA.close();
    mapB.close();
    unawaited(clientA.close());
    unawaited(clientB.close());
  });

  testWidgets('a style\'s directory is its address cut before its query and '
      'its fragment, and a style of no path claims nothing by it', (
    tester,
  ) async {
    final platformA = _Platform();
    final platformB = _Platform();
    final hook = _NativeHook(platformA.calls);
    addTearDown(hook.close);
    final shared = MapRequestHook();
    final client = _client();
    // A style of no path, its query naming one: it claims no address by a
    // directory, where a directory read as `/` would claim the whole host.
    final mapA = MapEngine(
      client,
      style: Uri.parse('https://tiles.example.test?style=alps/light/'),
      geolocation: const InertGeolocation(),
    );
    // A query and a fragment holding a `/` each: the directory is cut before
    // them, where a cut at the address's last `/` would claim nothing under
    // the style's own directory.
    final mapB = MapEngine(
      client,
      style: Uri.parse(
        'https://tiles.example.test/v1/terrains/alps/light/style.json'
        '?key=a/b#c/d',
      ),
      geolocation: const InertGeolocation(),
    );
    final surfaceA = MapLibreSurface(mapA, hook: shared)
      ..canvas = const Size(800, 600);
    final surfaceB = MapLibreSurface(mapB, hook: shared)
      ..canvas = const Size(800, 600);
    for (final (surface, platform) in [
      (surfaceA, platformA),
      (surfaceB, platformB),
    ]) {
      surface.connect(_controller(platform));
      await _settle(tester);
      surface.styleLoaded();
      await _settle(tester);
      surface.styleLoaded();
      await _settle(tester);
    }
    expect(hook.maps.keys, [1, 2]);

    final eventsA = <MapEvent>[];
    final eventsB = <MapEvent>[];
    final listeningA = mapA.events().listen(eventsA.add);
    addTearDown(listeningA.cancel);
    final listeningB = mapB.events().listen(eventsB.add);
    addTearDown(listeningB.cancel);
    const sprite =
        'https://tiles.example.test/v1/terrains/alps/light/sprite@2x.png';
    const elsewhere = 'https://tiles.example.test/v1/terrains/other/0-255.pbf';
    await hook.hear(tester, [(sprite, 404), (elsewhere, 404)]);
    expect(eventsB, [const MapEventFailure(url: sprite, status: 404)]);
    expect(
      eventsA,
      isEmpty,
      reason:
          'a style of no path claims nothing, and what no map claims is '
          'dropped while two are live',
    );

    surfaceA.close();
    surfaceB.close();
    mapA.close();
    mapB.close();
    unawaited(client.close());
  });

  testWidgets('the hook reports the tiles of the engine\'s own sources '
      'received, handed over again as they change', (tester) async {
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    expect(hook.sets.last.$2, isEmpty);

    map.addSource(_zones());
    await _settle(tester);
    expect(hook.sets.last.$2, [
      r'^https://tiles\.mountaya\.com/v1/tiles/zones/',
    ]);
    final sent = hook.sets.length;
    map.addLayer(
      MapLayer(
        id: 'zone-fills',
        type: tile_schema.TileLayerType.fill,
        source: 'zones',
        sourceLayer: 'zones',
        rank: LayerRank.zone.rank,
      ),
    );
    await _settle(tester);
    expect(hook.sets, hasLength(sent), reason: 'a layer moves no template');

    map.removeSource('zones');
    await _settle(tester);
    expect(hook.sets.last.$2, isEmpty);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('the credential is read again as a style is asked for, and the '
      'style asked for once the hook holds it', (tester) async {
    var visitor = 'visitor=1';
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc', cookies: (_) => visitor),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    expect(hook.sets.last.$1.first.headers['Cookie'], 'visitor=1');

    visitor = 'visitor=2';
    map.setStyle(winter);
    await _settle(tester);
    expect(hook.sets.last.$1.first.headers['Cookie'], 'visitor=2');
    final rules = platform.calls.lastIndexOf('setRules');
    final asked = platform.calls.indexOf('setStyle $winter');
    expect(asked, greaterThan(rules));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a refusal of a credential the map no longer sends is not told, '
      'the new one handed over and a refused style asked for again once', (
    tester,
  ) async {
    var visitor = 'visitor=1';
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc', cookies: (_) => visitor),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    )..addSource(_zones());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';

    // The visitor's session moved on: the refusals heard were of the cookie
    // the map sent before, and the map sends the new one from now on.
    visitor = 'visitor=2';
    await hook.hear(tester, [(zone, 401), (zone, 403)]);
    expect(events, isEmpty);
    expect(map.state.isAccessRequired, isFalse);
    expect(hook.sets.last.$1.first.headers['Cookie'], 'visitor=2');

    // A refusal of the credential the map sends now stands.
    await hook.hear(tester, [(zone, 401)]);
    expect(events, [const MapEventAccessRefused(status: 401, url: zone)]);
    expect(map.state.isAccessRequired, isTrue);

    // A style refused under a credential that moved is asked for again once.
    map.setStyle(winter);
    await _settle(tester);
    expect(_count(platform, 'setStyle $winter'), 1);
    visitor = 'visitor=3';
    await hook.hear(tester, [('$winter', 401)]);
    await _settle(tester);
    expect(_count(platform, 'setStyle $winter'), 2);
    expect(map.state.style, winter);
    visitor = 'visitor=4';
    await hook.hear(tester, [('$winter', 401)]);
    await _settle(tester);
    expect(
      _count(platform, 'setStyle $winter'),
      2,
      reason: 'a style is asked for again once an ask',
    );
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a refusal of a request sent under a credential the map no '
      'longer sends is not told in whichever batch it arrives, and one sent '
      'under the credential it sends now stands', (tester) async {
    var visitor = 'visitor=1';
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc', cookies: (_) => visitor),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    )..addSource(_zones());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    final number = hook.maps.keys.single;
    final sentFirst = hook.credentials[number] ?? -1;
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/4/8/5.pbf';
    const later = 'https://tiles.mountaya.com/v1/tiles/zones/4/7/6.pbf';
    const fresh = 'https://tiles.mountaya.com/v1/tiles/zones/6/33/22.pbf';

    // The visitor's session moves on: the tiles that left with the old
    // cookie are refused over two batches, the second heard after the hook
    // holds the new one.
    visitor = 'visitor=2';
    await hook.hear(tester, [(zone, 401)], sentUnder: (number, sentFirst));
    expect(hook.sets.last.$1.first.headers['Cookie'], 'visitor=2');
    final sentNow = hook.credentials[number] ?? -1;
    expect(sentNow, isNot(sentFirst));
    await hook.hear(
      tester,
      [(later, 401), (later, 403)],
      sentUnder: (number, sentFirst),
    );
    expect(
      events,
      isEmpty,
      reason:
          'a refusal of a cookie the map no longer sends is not told, in '
          'whichever batch it arrives',
    );
    expect(map.state.isAccessRequired, isFalse);

    // A refusal of a request sent under the cookie the map sends now stands.
    await hook.hear(tester, [(fresh, 401)], sentUnder: (number, sentNow));
    expect(events, [const MapEventAccessRefused(status: 401, url: fresh)]);
    expect(map.state.isAccessRequired, isTrue);

    // A style refused under a cookie that moved before its refusal arrived
    // is asked for again once, with nothing told.
    map.setStyle(winter);
    await _settle(tester);
    expect(_count(platform, 'setStyle $winter'), 1);
    final sentWithStyle = hook.credentials[number] ?? -1;
    visitor = 'visitor=3';
    await hook.hear(tester, [(zone, 401)], sentUnder: (number, sentWithStyle));
    await hook.hear(
      tester,
      [('$winter', 401)],
      sentUnder: (number, sentWithStyle),
    );
    await _settle(tester);
    expect(_count(platform, 'setStyle $winter'), 2);
    expect(map.state.style, winter);
    expect(events.whereType<MapEventAccessRefused>(), hasLength(1));
    expect(events.whereType<MapEventFailure>(), isEmpty);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('two live maps on one client: a stale refusal of a request the '
      'later map signed is told to neither, at the first token and at a '
      'rotation, and a stale style refusal is asked for again', (tester) async {
    // The session engine has minted nothing yet: the maps send the key alone.
    final sessions = _Sessions(const SessionSnapshot(isMinting: true));
    final client = Mountaya(
      credential: Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: SessionToken.source(sessions),
      ),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final mapA = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    )..addSource(_zones());
    final mapB = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platformA = _Platform();
    final platformB = _Platform();
    final hook = _NativeHook(platformA.calls);
    addTearDown(hook.close);
    final shared = MapRequestHook();
    final surfaceA = MapLibreSurface(mapA, hook: shared)
      ..canvas = const Size(800, 600);
    final surfaceB = MapLibreSurface(mapB, hook: shared)
      ..canvas = const Size(800, 600);
    for (final (surface, platform) in [
      (surfaceA, platformA),
      (surfaceB, platformB),
    ]) {
      surface.connect(_controller(platform));
      await _settle(tester);
      surface.styleLoaded();
      await _settle(tester);
      surface.styleLoaded();
      await _settle(tester);
    }
    // The later map holds the hook last: its rules give every request to the
    // Tile API its headers, the earlier map's tiles and style included.
    expect(hook.maps.keys, [1, 2]);
    final (keyOnlyRules, _) = hook.maps[2] ?? _none;
    expect(keyOnlyRules.first.headers.containsKey('X-Session-Token'), isFalse);
    final eventsA = <MapEvent>[];
    final eventsB = <MapEvent>[];
    final listening = [
      mapA.events().listen(eventsA.add),
      mapB.events().listen(eventsB.add),
    ];
    for (final each in listening) {
      addTearDown(each.cancel);
    }
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';

    // The first token: both maps hand the hook the new headers, and a tile of
    // the earlier map that left with the key alone is refused after.
    final keyOnly = hook.credentials[2] ?? -1;
    sessions.move(const SessionSnapshot(token: 'sess_one'));
    await _settle(tester);
    final (tokenRules, _) = hook.maps[2] ?? _none;
    expect(tokenRules.first.headers['X-Session-Token'], 'sess_one');
    await hook.hear(tester, [(zone, 401)], sentUnder: (2, keyOnly));
    expect(
      eventsA,
      isEmpty,
      reason:
          'a refusal of headers the signing map no longer gives is not told '
          'to the map that hears it',
    );
    expect(mapA.state.isAccessRequired, isFalse);
    expect(eventsB, isEmpty);

    // A rotation: the same.
    final firstToken = hook.credentials[2] ?? -1;
    sessions.move(const SessionSnapshot(token: 'sess_two'));
    await _settle(tester);
    await hook.hear(tester, [(zone, 403)], sentUnder: (2, firstToken));
    expect(eventsA, isEmpty);
    expect(mapA.state.isAccessRequired, isFalse);

    // A refusal of the headers the signing map gives now stands.
    await hook.hear(
      tester,
      [(zone, 401)],
      sentUnder: (2, hook.credentials[2] ?? -1),
    );
    expect(eventsA, [const MapEventAccessRefused(status: 401, url: zone)]);
    expect(eventsB, isEmpty);

    // The earlier map's style, signed by the later map's rules, is refused
    // under a token rotated since: asked for again, never given back.
    mapA.setStyle(winter);
    await _settle(tester);
    expect(_count(platformA, 'setStyle $winter'), 1);
    final signedWith = hook.credentials[2] ?? -1;
    sessions.move(const SessionSnapshot(token: 'sess_three'));
    await _settle(tester);
    await hook.hear(tester, [('$winter', 401)], sentUnder: (2, signedWith));
    await _settle(tester);
    expect(_count(platformA, 'setStyle $winter'), 2);
    expect(mapA.state.style, winter);
    expect(eventsA, [const MapEventAccessRefused(status: 401, url: zone)]);
    expect(eventsB, isEmpty);

    surfaceA.close();
    surfaceB.close();
    mapA.close();
    mapB.close();
    unawaited(client.close());
  });

  testWidgets('a refusal heard after a handover of the rules failed stands: '
      'the rules sent again carry the same credential', (tester) async {
    final client = _client();
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    final number = hook.maps.keys.single;
    final sent = hook.credentials[number] ?? -1;

    // A new source's templates are handed over, and the handover fails.
    hook.isRefusingNext = true;
    map.addSource(_zones());
    await _settle(tester);
    expect(hook.isRefusingNext, isFalse);
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';

    // The batch's read sends the rules again, with the credential they held.
    await hook.hear(tester, [(zone, 401)], sentUnder: (number, sent));
    expect(hook.credentials[number], sent);
    expect(events, [const MapEventAccessRefused(status: 401, url: zone)]);
    expect(map.state.isAccessRequired, isTrue);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a cookie source that throws has the hook block the map\'s '
      'requests to the Tile API, the map still asks for its style, and a '
      'request blocked so is told as an error carrying what the read threw', (
    tester,
  ) async {
    final locked = StateError('the cookie jar is locked');
    final client = Mountaya(
      credential: Credential.share(
        token: 'share_abc',
        cookies: (_) => throw locked,
      ),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    )..addSource(_zones());
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    expect(_count(platform, 'setStyle $topo'), 1);
    // The client's rule blocks every request to the Tile API while the read
    // throws, and carries no credential: a request under the share token
    // alone would read what it alone reads.
    final clientRule = hook.sets.last.$1.first;
    expect(clientRule.blocks, isTrue);
    expect(clientRule.headers, {
      'Accept-Language': '*',
      'X-Mountaya-Client': clientIdentity,
    });
    expect(
      [for (final rule in hook.sets.last.$1.skip(1)) rule.blocks],
      [for (final _ in hook.sets.last.$1.skip(1)) false],
    );

    // The hook never sent the tile and heard it as reaching no answer: it is
    // told as an error carrying the read's failure.
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    const zone = 'https://tiles.mountaya.com/v1/tiles/zones/3/4/5.pbf';
    await hook.hear(tester, [(zone, null)]);
    expect(events, [MapEventFailure(url: zone, status: null, cause: locked)]);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a style that never loads gives the map back the one shown once '
      'its deadline passes', (tester) async {
    final client = _client();
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);

    map.setStyle(winter);
    await _settle(tester);
    expect(platform.calls.last, 'setStyle $winter');
    await tester.pump(const Duration(seconds: 29));
    expect(events, isEmpty);
    expect(map.state.style, winter);

    // No answer and no load: an offline request iOS never reported, or a
    // document that did not parse.
    await tester.pump(const Duration(seconds: 2));
    await _settle(tester);
    expect(events, [MapEventFailure(url: '$winter', status: null)]);
    expect(map.state.style, topo);
    expect(platform.calls.last, 'setStyle $topo');

    // The style shown loads again within its own deadline: nothing more.
    surface.styleLoaded();
    await _settle(tester);
    await tester.pump(const Duration(seconds: 31));
    expect(events, hasLength(1));
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a style refused under the credential the map sends is told '
      'once, as a refusal and never as an error, its deadline passing too, '
      'and a style failing otherwise is an error', (tester) async {
    final client = _client();
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    final number = hook.maps.keys.single;
    final sent = hook.credentials[number] ?? -1;

    for (final status in [401, 402, 403]) {
      events.clear();
      final winter = Uri.parse(
        'https://tiles.mountaya.com/styles/winter-$status.json',
      );
      map.setStyle(winter);
      await _settle(tester);
      expect(platform.calls.last, 'setStyle $winter');

      // The style switched to is refused under the credential the map sends
      // now: the style shown is given back and asked for again.
      await hook.hear(tester, [('$winter', status)], sentUnder: (number, sent));
      await _settle(tester);
      expect(map.state.style, topo);
      expect(platform.calls.last, 'setStyle $topo');

      // The style shown is refused so too, which leaves nothing to give back,
      // so its deadline alone could still tell it: it does not.
      await hook.hear(tester, [('$topo', status)], sentUnder: (number, sent));
      await tester.pump(const Duration(seconds: 31));
      await _settle(tester);
      expect(events, [
        MapEventAccessRefused(status: status, url: '$winter'),
        MapEventAccessRefused(status: status, url: '$topo'),
      ], reason: 'a $status of a style is told once, as a refusal alone');
      expect(map.state.style, topo);
      expect(map.state.isAccessRequired, isTrue);
      surface.styleLoaded();
      await _settle(tester);
    }

    // A style failing with any other status, or with none, is an error.
    for (final status in [404, null]) {
      events.clear();
      final missing = Uri.parse(
        'https://tiles.mountaya.com/styles/missing.json',
      );
      map.setStyle(missing);
      await _settle(tester);
      await hook.hear(
        tester,
        [('$missing', status)],
        sentUnder: (number, sent),
      );
      await _settle(tester);
      expect(events, [MapEventFailure(url: '$missing', status: status)]);
      expect(map.state.style, topo);
      surface.styleLoaded();
      await _settle(tester);
    }
    surface.close();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a load MapLibre tells once the map moved on to a newer style '
      'is not the newer style\'s: refused, the newer one gives back the style '
      'shown, which answers nothing as it loads from the cache, and the '
      'refusal stands until a style the map asks for loads', (tester) async {
    final client = _client();
    final topo = Uri.parse('https://tiles.mountaya.com/styles/topo.json');
    final summer = Uri.parse('https://tiles.mountaya.com/styles/summer.json');
    final winter = Uri.parse('https://tiles.mountaya.com/styles/winter.json');
    final map = MapEngine(
      client,
      style: topo,
      geolocation: const InertGeolocation(),
    );
    final platform = _Platform();
    final (surface, hook) = await _drawn(tester, map, platform);
    addTearDown(hook.close);
    final events = <MapEvent>[];
    final listening = map.events().listen(events.add);
    addTearDown(listening.cancel);
    final number = hook.maps.keys.single;
    final sent = hook.credentials[number] ?? -1;
    // The native map holds no style from the moment it is handed one until
    // that one loads, and holds topo now.
    platform.isStyleLoaded = true;

    for (final handedOver in [true, false]) {
      // The reader taps through two base maps: summer loads, and MapLibre
      // tells of it late, once the engine asks for winter, after the map was
      // handed winter or before it was.
      map.setStyle(summer);
      await _settle(tester);
      expect(platform.calls.last, 'setStyle $summer');
      platform.isStyleLoaded = true;
      map.setStyle(winter);
      if (handedOver) {
        await _settle(tester);
        expect(platform.calls.last, 'setStyle $winter');
      }
      surface.styleLoaded();
      await _settle(tester);
      expect(platform.calls.last, 'setStyle $winter');

      // Winter is refused: summer's late load was no load of winter's, so
      // the style shown, topo, is given back.
      events.clear();
      await hook.hear(tester, [('$winter', 401)], sentUnder: (number, sent));
      await _settle(tester);
      expect(events, [MapEventAccessRefused(status: 401, url: '$winter')]);
      expect(map.state.style, topo, reason: 'handed over: $handedOver');
      expect(platform.calls.last, 'setStyle $topo');

      // Topo loads again from MapLibre's cache, no request answered: the
      // base map given back answers nothing as it loads, so winter's refusal
      // stands, and its deadline passes with nothing more.
      platform.isStyleLoaded = true;
      surface.styleLoaded();
      await _settle(tester);
      await tester.pump(const Duration(seconds: 31));
      await _settle(tester);
      expect(events, [MapEventAccessRefused(status: 401, url: '$winter')]);
      expect(map.state.isAccessRequired, isTrue);
    }

    // A style the map asks for loads: the refusal ends, and that is told.
    events.clear();
    map.setStyle(summer);
    await _settle(tester);
    expect(platform.calls.last, 'setStyle $summer');
    platform.isStyleLoaded = true;
    surface.styleLoaded();
    await _settle(tester);
    expect(events, [const MapEventAccessRestored()]);
    expect(map.state.isAccessRequired, isFalse);
    surface.close();
    map.close();
    unawaited(client.close());
  });

  group('hot-path budgets', () {
    testWidgets('hot-path budget channel-queries: sixty hover frames of five '
        'moves each over a style of ten layers ask the native map at most '
        'channelQueriesBudget queries a frame on a miss, and one more per '
        'itinerary layer on a hit', (tester) async {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      var onRoute = false;
      final platform = _Platform()
        ..style = jsonEncode({
          'version': 8,
          'sources': {
            'base': {'type': 'vector'},
          },
          'layers': [
            {'id': 'background', 'type': 'background'},
            {'id': 'roads', 'type': 'line', 'source': 'base'},
            {'id': 'peaks', 'type': 'circle', 'source': 'base'},
          ],
        })
        ..features = (layers) => [
          if (onRoute)
            {
              'type': 'Feature',
              'id': 7,
              'properties': {'name': 'Tour'},
              'geometry': {
                'type': 'LineString',
                'coordinates': [
                  [6.86, 45.83],
                  [6.87, 45.84],
                ],
              },
            },
        ];
      final (surface, hook) = await _drawn(tester, map, platform);
      addTearDown(hook.close);
      const itineraryLayers = ['route', 'route-casing', 'stops'];
      map
        ..addSource(
          MapSource.geoJson(
            id: 'trail',
            data: GeoJsonFeatureCollection(const []),
          ),
        )
        ..addSource(
          MapSource.tiled(
            id: 'dem',
            kind: MapSourceKind.raster,
            tiles: const [
              'https://tiles.mountaya.com/v1/hillshade/{z}/{x}/{y}',
            ],
            zoom: const ZoomBounds(minZoom: 0, maxZoom: 14),
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'shade',
            type: tile_schema.TileLayerType.raster,
            source: 'dem',
            rank: LayerRank.hillshade.rank,
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'zones',
            type: tile_schema.TileLayerType.fill,
            source: 'trail',
            rank: LayerRank.zone.rank,
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'route',
            type: tile_schema.TileLayerType.line,
            source: 'trail',
            rank: LayerRank.itineraryLine.rank,
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'route-casing',
            type: tile_schema.TileLayerType.line,
            source: 'trail',
            rank: LayerRank.itineraryLine.rank,
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'pois',
            type: tile_schema.TileLayerType.symbol,
            source: 'trail',
            rank: LayerRank.poi.rank,
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'stops',
            type: tile_schema.TileLayerType.circle,
            source: 'trail',
            rank: LayerRank.itineraryPoint.rank,
          ),
        );
      platform.onCameraMovePlatform(
        const CameraPosition(target: LatLng(45.83, 6.86), zoom: 12),
      );
      await _settle(tester);
      final hovers = <MapEventFeatureHover>[];
      final listening = map.events().listen((event) {
        if (event is MapEventFeatureHover) hovers.add(event);
      });
      addTearDown(listening.cancel);
      platform.queries.clear();

      // Thirty frames off the route, then thirty on it, the pointer moving five times in each.
      final ends = <List<double>>[];
      final asked = <int>[];
      for (var frame = 0; frame < 60; frame += 1) {
        onRoute = frame >= 30;
        final before = platform.queries.length;
        for (var move = 0; move < 5; move += 1) {
          surface.hover([100 + frame * 5.0 + move, 300]);
        }
        ends.add(surface.projection.position([100 + frame * 5.0 + 4, 300]));
        await _settle(tester);
        asked.add(platform.queries.length - before);
      }

      // The control: every frame was told where the pointer ended it, those on the route with
      // the line found there, and nothing but the itinerary's layers was ever asked about.
      expect([for (final hover in hovers) hover.position], ends);
      expect([
        for (final hover in hovers.skip(30)) hover.features.length,
      ], everyElement(greaterThan(0)));
      expect({
        for (final layers in platform.queries) ...layers,
      }, itineraryLayers.toSet());
      expect(
        asked.take(30),
        everyElement(lessThanOrEqualTo(channelQueriesBudget)),
        reason: 'queries a frame off the route',
      );
      expect(
        asked.skip(30),
        everyElement(
          lessThanOrEqualTo(channelQueriesBudget + itineraryLayers.length),
        ),
        reason: 'queries a frame on the route',
      );
      surface.close();
      map.close();
      unawaited(client.close());
    });

    testWidgets('hot-path budget source-pushes: thirty changes to one of five '
        'GeoJSON sources, and sixty scrub frames, each send the renderer at '
        'most sourcePushesBudget sources', (tester) async {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final platform = _Platform();
      final (surface, hook) = await _drawn(tester, map, platform);
      addTearDown(hook.close);
      GeoJsonFeatureCollection trail(int source, int change) =>
          GeoJsonFeatureCollection([
            GeoJsonFeature(
              geometry: GeoJsonLineString([
                [6.8 + source * 0.01, 45.8],
                [6.81 + source * 0.01, 45.8 + change * 0.001],
              ]),
              properties: const {},
            ),
          ]);
      for (var source = 0; source < 3; source += 1) {
        map
          ..addSource(
            MapSource.geoJson(id: 'trail-$source', data: trail(source, 0)),
          )
          ..addLayer(
            MapLayer(
              id: 'line-$source',
              type: tile_schema.TileLayerType.line,
              source: 'trail-$source',
              rank: LayerRank.itineraryLine.rank,
            ),
          );
      }
      map
        ..setGeometry(
          const GeoJsonLineString([
            [6.8, 45.8],
            [6.9, 45.9],
          ]),
          GeometrySlot.preview,
        )
        ..setGeometry(
          const GeoJsonLineString([
            [6.8, 45.9],
            [6.9, 45.8],
          ]),
          GeometrySlot.highlight,
        )
        ..addMarker(const MapMarker(id: 'hut', position: [6.86, 45.83]));
      await _settle(tester);

      // Each change replaces the features of one source the map draws.
      final changed = <List<Object?>>[];
      for (var change = 0; change < 30; change += 1) {
        final from = platform.invocations.length;
        map.addSource(
          MapSource.geoJson(
            id: 'trail-${change % 3}',
            data: trail(change % 3, change + 1),
          ),
        );
        await _settle(tester);
        changed.add(_made(platform, #setGeoJsonSource, from: from));
      }

      // A scrub along one leg: the profile's link moving its marker three times a frame.
      const leg = GeoJsonLineString([
        [6.8, 45.8],
        [6.9, 45.8],
      ]);
      final link = MapLink(profileCursorMarkerId);
      final scrubbed = <List<Object?>>[];
      for (var frame = 0; frame < 60; frame += 1) {
        final from = platform.invocations.length;
        for (var move = 0; move < 3; move += 1) {
          link.schedule(
            MapTarget(
              lngLat: [6.8 + frame * 0.001 + move * 0.0002, 45.8],
              stretch: leg,
              stretchKey: 'climb',
            ),
            map,
            map,
          );
        }
        await _settle(tester);
        scrubbed.add(_made(platform, #setGeoJsonSource, from: from));
      }

      // The control: each change sent the source it changed, and each scrub frame after the
      // first moved the cursor, which stood where the frame's last move left it.
      expect(changed, [
        for (var change = 0; change < 30; change += 1) ['trail-${change % 3}'],
      ]);
      expect(scrubbed.skip(1), everyElement(contains(_markers)));
      final cursor = map.state.markers.singleWhere(
        (marker) => marker.id == profileCursorMarkerId,
      );
      expect(cursor.position, [6.8 + 59 * 0.001 + 2 * 0.0002, 45.8]);
      expect(
        [
          for (final sent in [...changed, ...scrubbed]) sent.length,
        ],
        everyElement(lessThanOrEqualTo(sourcePushesBudget)),
        reason: 'sources sent again by a change and by a scrub frame',
      );
      surface.close();
      map.close();
      unawaited(client.close());
    });

    testWidgets('hot-path budget pin-images: forty markers of four looks moved '
        'and pinned again thirty times draw each look at most '
        'pinImagesBudget times', (tester) async {
      final client = _client();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final platform = _Platform();
      final (surface, hook) = await _drawn(tester, map, platform);
      addTearDown(hook.close);
      MapMarker marker(int index, int change) => MapMarker(
        id: 'marker-$index',
        position: [6.8 + index * 0.002, 45.8 + change * 0.0005],
        color: index.isEven ? '#e64980' : null,
        glyph: index % 4 < 2 ? 'camping' : null,
      );
      for (var index = 0; index < 40; index += 1) {
        map.addMarker(marker(index, 0));
      }
      await _settle(tester);
      await _painted(tester);

      // Each change moves a fifth of the markers and pins one of them again, of a look the map
      // already draws.
      for (var change = 1; change <= 30; change += 1) {
        for (var index = change % 5; index < 40; index += 5) {
          map.editMarker(
            'marker-$index',
            position: marker(index, change).position,
          );
        }
        map
          ..removeMarker('marker-${change % 40}')
          ..addMarker(marker(change % 40, change));
        await _settle(tester);
      }
      await _painted(tester);

      final drawn = <Object?, int>{};
      for (final id in _made(platform, #addImage)) {
        drawn[id] = (drawn[id] ?? 0) + 1;
      }
      // The control: every look was drawn, and every marker shows one of them.
      final accent = themeTokenValue(
        ElementTokens.standard.accent,
        ThemeScheme.light,
      ).hex;
      final looks = {
        'mountaya-renderer-pin-#e64980-camping',
        'mountaya-renderer-pin-#e64980-.',
        'mountaya-renderer-pin-$accent-camping',
        'mountaya-renderer-pin-$accent-.',
      };
      expect(drawn.keys.toSet(), looks);
      final shown = switch (_lastGeoJson(platform, _markers)) {
        {'features': final List<Object?> features} => {
          for (final feature in features)
            if (feature case {'properties': {'image': final image}}) image,
        },
        _ => const <Object?>{},
      };
      expect(shown, looks);
      expect(
        drawn.values,
        everyElement(lessThanOrEqualTo(pinImagesBudget)),
        reason: 'drawings of each look',
      );
      surface.close();
      map.close();
      unawaited(client.close());
    });
  });
}
