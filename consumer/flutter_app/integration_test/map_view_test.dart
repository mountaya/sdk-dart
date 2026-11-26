import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mountaya_client/tile_schema.dart' show TileLayerType;
import 'package:mountaya_consumer_app/sdk.dart';

/// Pumps until [done] holds, a tenth of a second at a time, for at most [turns] of them.
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  int turns = 300,
}) async {
  for (var turn = 0; turn < turns && !done(); turn += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A Tile API on the device's own loopback: it answers the style a map asks for with no source,
/// and a tile of the zones with the status the test holds, recording every request it was sent.
final class _TileServer {
  _TileServer._(this._server) {
    _answering = _server.listen((request) => unawaited(_answer(request)));
  }

  static Future<_TileServer> start() async =>
      _TileServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;

  /// The subscription answering the server's requests, cancelled by [close].
  late final StreamSubscription<HttpRequest> _answering;

  /// Every request sent, its path and its headers by their lowercased names.
  final List<(String, Map<String, String>)> requests = [];

  /// The status a tile of the zones is answered with.
  int tileStatus = HttpStatus.unauthorized;

  /// Where the server answers, as the client's Tile API origin.
  Uri get origin => Uri.parse('http://127.0.0.1:${_server.port}');

  /// The headers of the requests sent to [path] and under it.
  List<Map<String, String>> sentTo(String path) => [
    for (final (sent, headers) in requests)
      if (sent.startsWith(path)) headers,
  ];

  Future<void> _answer(HttpRequest request) async {
    final headers = <String, String>{};
    request.headers.forEach(
      (name, values) => headers[name] = values.join(', '),
    );
    requests.add((request.uri.path, headers));
    final response = request.response;
    if (request.uri.path == '/styles/refused.json') {
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write('{"version":8,"sources":{},"layers":[]}');
    } else if (request.uri.path.startsWith('/v1/tiles/zones/')) {
      response
        ..statusCode = tileStatus
        ..headers.set('cache-control', 'no-store');
    } else {
      response.statusCode = HttpStatus.notFound;
    }
    await response.close();
  }

  Future<void> close() async {
    await _answering.cancel();
    await _server.close(force: true);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a MapView over a MapEngine creates its map on the device', (
    tester,
  ) async {
    // A client with a key that fetches nothing: the map draws no style of the API's, so the
    // test asks nothing of the network.
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_device_test'),
    );
    final map = MapEngine(client)
      ..addMarker(
        const MapMarker(
          id: 'summit',
          position: [6.8652, 45.8326],
          label: 'Mont Blanc',
        ),
      );
    // The app reaches maplibre_gl's controller through onReady alone, its type inferred, so it
    // declares no MapLibre of its own.
    final ready = Completer<void>();
    Future<Map<String, String>> Function()? readHeaders;
    Future<List<Object?>> Function()? readLayers;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MapView(
          engine: map,
          onReady: (controller) {
            readHeaders = controller.getCustomHeaders;
            readLayers = controller.getLayerIds;
            if (!ready.isCompleted) ready.complete();
          },
        ),
      ),
    );
    await _pumpUntil(tester, () => ready.isCompleted);
    expect(
      ready.isCompleted,
      isTrue,
      reason: 'the map is created and its first style drawn',
    );
    // The credential reaches MapLibre through the elements package's own request hook, so
    // maplibre_gl's own header slot is left empty.
    expect(await readHeaders?.call() ?? const {}, isEmpty);

    // The engine's layers are drawn on the live style, under the markers' own.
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
          type: TileLayerType.line,
          source: 'trail',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    for (var turn = 0; turn < 20; turn += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final layers = [
      for (final id in await readLayers?.call() ?? const []) '$id',
    ];
    expect(layers, containsAllInOrder(['route', 'mountaya-renderer-markers']));

    // The engine draws on the live map: the projection reads the camera MapLibre reports.
    final point = map.project([6.8652, 45.8326]);
    expect(point[0].isFinite && point[1].isFinite, isTrue);

    await tester.pumpWidget(const SizedBox());
    map.close();
    unawaited(client.close());
  });

  testWidgets(
    'a key the Tile API refuses is told as a refusal of access at the tile, and a tile '
    'received ends it',
    (tester) async {
      final server = await _TileServer.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_refused'),
        baseUrls: BaseUrls(tiles: server.origin),
      );
      final map = MapEngine(
        client,
        style: server.origin.resolve('/styles/refused.json'),
        camera: const CameraPose(
          center: [6.86, 45.83],
          zoom: 2,
          pitch: 0,
          bearing: 0,
        ),
        requestRules: [
          MapRequestRule(
            pattern: RegExp('/styles/'),
            headers: const {'X-Trace': 'device'},
          ),
        ],
      );
      final events = <MapEvent>[];
      final listening = map.events().listen(events.add);
      addTearDown(listening.cancel);
      final ready = Completer<void>();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MapView(
            engine: map,
            onReady: (_) {
              if (!ready.isCompleted) ready.complete();
            },
          ),
        ),
      );
      await _pumpUntil(tester, () => ready.isCompleted);
      expect(
        ready.isCompleted,
        isTrue,
        reason: 'the style the server answers is drawn',
      );

      map
        ..addSource(
          MapSource.tiled(
            id: 'zones',
            kind: MapSourceKind.vector,
            tiles: ['${server.origin}/v1/tiles/zones/{z}/{x}/{y}.pbf'],
            zoom: const ZoomBounds(minZoom: 0, maxZoom: 14),
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'zone-fills',
            type: TileLayerType.fill,
            source: 'zones',
            sourceLayer: 'zones',
            rank: LayerRank.zone.rank,
          ),
        );
      await _pumpUntil(
        tester,
        () => events.whereType<MapEventAccessRefused>().isNotEmpty,
      );
      final refused = events.whereType<MapEventAccessRefused>().first;
      expect(refused.status, HttpStatus.unauthorized);
      expect(refused.url, startsWith('${server.origin}/v1/tiles/zones/'));
      expect(map.state.isAccessRequired, isTrue);
      expect(events.whereType<MapEventFailure>(), isEmpty);

      // The hook gave every request to the Tile API the client's credential and the SDK's name, and
      // the style request the app's own rule beside them.
      final style = server.sentTo('/styles/').first;
      expect(style['x-api-key'], 'pk_device_refused');
      expect(style['x-trace'], 'device');
      expect(style['x-mountaya-client'], startsWith('mountaya-dart/'));
      final tile = server.sentTo('/v1/tiles/zones/').first;
      expect(tile['x-api-key'], 'pk_device_refused');
      expect(tile['accept-language'], '*');
      expect(tile.containsKey('x-trace'), isFalse);

      // The server takes the key again: the tiles a camera move asks for end the refusal.
      server.tileStatus = HttpStatus.ok;
      map.jump(const CameraTarget(zoom: 4));
      await _pumpUntil(
        tester,
        () => events.whereType<MapEventAccessRestored>().isNotEmpty,
      );
      expect(events.whereType<MapEventAccessRestored>(), hasLength(1));
      expect(map.state.isAccessRequired, isFalse);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await server.close();
    },
  );
}
