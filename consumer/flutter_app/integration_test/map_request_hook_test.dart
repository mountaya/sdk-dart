import 'dart:async';
import 'dart:convert';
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

/// A Tile API on the device's own loopback, reached as `127.0.0.1` and as `[::1]`, two hosts of
/// one server: it answers a style with no source, a redirect to its other host, two styles each
/// redirected, on its own host and to the other, to a refusal, a tile of the zones with the status
/// [tileStatus] states, or, where [acceptedCookie] names one, 200 to a tile carrying that cookie
/// and 401 to any other, a tile of the moved source redirected on its own host to an answer of
/// [movedStatus], and a style whose one source it names by the address of its TileJSON, which
/// credits OpenStreetMap's contributors ([osmCredit]), recording every request it was sent.
final class _Origin {
  _Origin._(this._server) {
    _answering = _server.listen((request) => unawaited(_answer(request)));
  }

  static Future<_Origin> start() async => _Origin._(
    await HttpServer.bind(InternetAddress.anyIPv6, 0, v6Only: false),
  );

  final HttpServer _server;

  /// The subscription answering the server's requests, cancelled by [close].
  late final StreamSubscription<HttpRequest> _answering;

  /// Every request sent: its host, its path and its headers by their lowercased names.
  final List<(String, String, Map<String, String>)> requests = [];

  /// The status a tile of the zones is answered with, where no cookie is asked for.
  int tileStatus = HttpStatus.ok;

  /// The one `Cookie` a tile is answered with 200 for, or `null` where [tileStatus] answers.
  String? acceptedCookie;

  /// The status a tile of the moved source is answered with where its redirect leads.
  int movedStatus = HttpStatus.unauthorized;

  /// What a tile of the slow source waits for before it is redirected to [elsewhere]: each is held
  /// until the test completes it.
  final Completer<void> slowGate = Completer<void>();

  /// The origin the client is configured with.
  Uri get origin => Uri.parse('http://127.0.0.1:${_server.port}');

  /// The same server under another host, which no rule anchored to [origin] finds.
  Uri get elsewhere => Uri.parse('http://[::1]:${_server.port}');

  /// The headers of the requests sent to [path] and under it.
  List<Map<String, String>> sentTo(String path) => [
    for (final (_, sent, headers) in requests)
      if (sent.startsWith(path)) headers,
  ];

  /// The tiles of the zones answered and the status each got, in order.
  final List<(String?, int)> tiles = [];

  /// The `timestamp` each tile of the forecast overlay was asked with, `null` for none, in order.
  final List<String?> forecastTiles = [];

  Future<void> _answer(HttpRequest request) async {
    final headers = <String, String>{};
    request.headers.forEach(
      (name, values) => headers[name] = values.join(', '),
    );
    final path = request.uri.path;
    requests.add((request.headers.host ?? '', path, headers));
    final response = request.response;
    if (path == '/styles/redirect.json') {
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', '$elsewhere/landing/style.json');
    } else if (path == '/styles/refused-here.json') {
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', '$origin/landing/refused.json');
    } else if (path == '/styles/refused-away.json') {
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', '$elsewhere/landing/refused.json');
    } else if (path == '/landing/refused.json') {
      response.statusCode = HttpStatus.unauthorized;
    } else if (path.startsWith('/v1/tiles/moved/')) {
      final tile = path.substring('/v1/tiles/moved/'.length);
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', '$origin/landing/tiles/$tile')
        ..headers.set('cache-control', 'no-store');
    } else if (path.startsWith('/v1/tiles/slow/')) {
      await slowGate.future;
      final tile = path.substring('/v1/tiles/slow/'.length);
      response
        ..statusCode = HttpStatus.found
        ..headers.set('location', '$elsewhere/landing/slow/$tile')
        ..headers.set('cache-control', 'no-store');
    } else if (path.startsWith('/landing/slow/')) {
      response
        ..statusCode = HttpStatus.ok
        ..headers.set('cache-control', 'no-store');
    } else if (path.startsWith('/landing/tiles/')) {
      response
        ..statusCode = movedStatus
        ..headers.set('cache-control', 'no-store');
    } else if (path == '/styles/credited.json') {
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'version': 8,
            'sources': {
              'openmaptiles': {
                'type': 'vector',
                'url': '$origin/sources/openmaptiles.json',
              },
            },
            'layers': [
              {
                'id': 'roads',
                'type': 'line',
                'source': 'openmaptiles',
                'source-layer': 'roads',
              },
            ],
          }),
        );
    } else if (path == '/sources/openmaptiles.json') {
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'tilejson': '3.0.0',
            'tiles': ['$origin/v1/tiles/openmaptiles/{z}/{x}/{y}.pbf'],
            'minzoom': 0,
            'maxzoom': 14,
            'attribution': osmCredit,
          }),
        );
    } else if (path.startsWith('/v1/tiles/openmaptiles/')) {
      response
        ..statusCode = HttpStatus.noContent
        ..headers.set('cache-control', 'no-store');
    } else if (path == '/v1/tile-layers') {
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'data': _forecastCatalogue(origin)}));
    } else if (path.startsWith('/v1/overlays/forecast/')) {
      forecastTiles.add(request.uri.queryParameters['timestamp']);
      response
        ..statusCode = HttpStatus.noContent
        ..headers.set('cache-control', 'no-store');
    } else if (path.startsWith('/styles/') || path == '/landing/style.json') {
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write('{"version":8,"sources":{},"layers":[]}');
    } else if (path.startsWith('/v1/tiles/zones/')) {
      final cookie = headers['cookie'];
      final status = switch (acceptedCookie) {
        null => tileStatus,
        final accepted when cookie == accepted => HttpStatus.ok,
        _ => HttpStatus.unauthorized,
      };
      tiles.add((cookie, status));
      response
        ..statusCode = status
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

  /// The credit the TileJSON of the credited style's source states.
  static const String osmCredit =
      '<a href="https://www.openstreetmap.org/copyright">© OpenStreetMap contributors</a>';
}

/// A layers catalogue under [origin] holding one classic overlay, `forecast`, which the server
/// stamps with an instant, one vector source of one fill layer.
Map<String, Object?> _forecastCatalogue(Uri origin) {
  Map<String, Object?> overlay(String slug, {bool stamped = false}) => {
    'capabilities': {
      'client': {'timestamp': false},
      'server': {'timestamp': stamped},
    },
    'content_type': 'application/x-protobuf',
    'id': slug,
    'locales': <String, Object?>{},
    'slug': slug,
    'sources': stamped
        ? [
            {
              'id': slug,
              'layers': [
                {
                  'id': '$slug-fills',
                  'key': slug,
                  'layout': null,
                  'paint': null,
                  'source_layer': slug,
                  'type': 'fill',
                  'zoom_max': 22,
                  'zoom_min': 0,
                },
              ],
              'tiles': ['$origin/v1/overlays/$slug/{z}/{x}/{y}.pbf'],
              'type': 'vector',
              'zoom_max': 14,
              'zoom_min': 0,
            },
          ]
        : <Object?>[],
  };
  return {
    'elevation': {
      'id': 'elevation',
      'tile_size': 512,
      'url': '$origin/elevation.json',
    },
    'itineraries': overlay('itineraries'),
    'zones': overlay('zones'),
    'terrains': <Object?>[],
    'overlays': [
      {
        'children': [overlay('forecast', stamped: true)],
        'id': 'conditions',
        'locales': <String, Object?>{},
        'slug': 'conditions',
      },
    ],
  };
}

/// The vector source [id] under [origin], the zones unless another is named, and the layer
/// drawing it.
void _drawZones(MapEngine map, Uri origin, {String id = 'zones'}) => map
  ..addSource(
    MapSource.tiled(
      id: id,
      kind: MapSourceKind.vector,
      tiles: ['$origin/v1/tiles/$id/{z}/{x}/{y}.pbf'],
      zoom: const ZoomBounds(minZoom: 0, maxZoom: 14),
    ),
  )
  ..addLayer(
    MapLayer(
      id: '$id-fills',
      type: TileLayerType.fill,
      source: id,
      sourceLayer: 'zones',
      rank: LayerRank.zone.rank,
    ),
  );

/// A map over [client] on [style], at a zoom that asks for a few tiles, or at [zoom].
MapEngine _map(Mountaya client, Uri style, {double zoom = 2}) => MapEngine(
  client,
  style: style,
  camera: CameraPose(
    center: const [6.86, 45.83],
    zoom: zoom,
    pitch: 0,
    bearing: 0,
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'two live maps on two origins each send their own credential, and each hears its own '
    'refusals alone',
    (tester) async {
      final first = await _Origin.start();
      final second = await _Origin.start();
      first.tileStatus = HttpStatus.unauthorized;
      final firstClient = Mountaya(
        credential: Credential.publishable(key: 'pk_device_first'),
        baseUrls: BaseUrls(tiles: first.origin),
      );
      final secondClient = Mountaya(
        credential: Credential.share(token: 'share_device_second'),
        baseUrls: BaseUrls(tiles: second.origin),
      );
      final firstMap = _map(
        firstClient,
        first.origin.resolve('/styles/first.json'),
      );
      final secondMap = _map(
        secondClient,
        second.origin.resolve('/styles/second.json'),
      );
      final firstEvents = <MapEvent>[];
      final secondEvents = <MapEvent>[];
      final listening = [
        firstMap.events().listen(firstEvents.add),
        secondMap.events().listen(secondEvents.add),
      ];
      for (final each in listening) {
        addTearDown(each.cancel);
      }
      final ready = [Completer<void>(), Completer<void>()];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              for (final (index, map) in [firstMap, secondMap].indexed)
                Expanded(
                  child: MapView(
                    engine: map,
                    onReady: (_) {
                      if (!ready[index].isCompleted) ready[index].complete();
                    },
                  ),
                ),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, () => ready.every((each) => each.isCompleted));
      expect(ready.every((each) => each.isCompleted), isTrue);

      _drawZones(firstMap, first.origin);
      _drawZones(secondMap, second.origin);
      await _pumpUntil(
        tester,
        () =>
            firstEvents.whereType<MapEventAccessRefused>().isNotEmpty &&
            second.sentTo('/v1/tiles/zones/').isNotEmpty,
      );
      expect(firstEvents.whereType<MapEventAccessRefused>(), isNotEmpty);
      expect(
        secondEvents.whereType<MapEventAccessRefused>(),
        isEmpty,
        reason: 'a map hears none of the other map\'s refusals',
      );
      expect(firstMap.state.isAccessRequired, isTrue);
      expect(secondMap.state.isAccessRequired, isFalse);

      // Each origin was sent its own map's credential, and never the other's.
      for (final headers in first.sentTo('/')) {
        expect(headers['x-api-key'], 'pk_device_first');
        expect(headers.containsKey('x-share-token'), isFalse);
      }
      for (final headers in second.sentTo('/')) {
        expect(headers['x-share-token'], 'share_device_second');
        expect(headers.containsKey('x-api-key'), isFalse);
      }

      await tester.pumpWidget(const SizedBox());
      firstMap.close();
      secondMap.close();
      unawaited(firstClient.close());
      unawaited(secondClient.close());
      await first.close();
      await second.close();
    },
  );

  testWidgets(
    'a request whose credential cannot be read never leaves, and is told as an error carrying '
    'what the read threw',
    (tester) async {
      final origin = await _Origin.start();
      final locked = StateError('the cookie jar is locked');
      final client = Mountaya(
        credential: Credential.share(
          token: 'share_device',
          cookies: (_) => throw locked,
        ),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final style = origin.origin.resolve('/styles/blocked.json');
      final map = _map(client, style);
      final events = <MapEvent>[];
      final listening = map.events().listen(events.add);
      addTearDown(listening.cancel);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MapView(engine: map),
        ),
      );
      await _pumpUntil(
        tester,
        () => events.whereType<MapEventFailure>().any(
          (failure) => failure.url == '$style',
        ),
      );
      final failures = events.whereType<MapEventFailure>().toList();
      expect(
        failures.map((failure) => failure.url),
        contains('$style'),
        reason: 'the style asked for is told as failed: told $events',
      );
      for (final failure in failures) {
        expect(failure.status, isNull, reason: 'no request met an answer');
        expect(failure.cause, same(locked));
      }
      expect(events.whereType<MapEventAccessRefused>(), isEmpty);
      // A while longer: nothing the map asks for under the Tile API ever reaches it.
      await _pumpUntil(tester, () => false, turns: 20);
      expect(
        origin.requests,
        isEmpty,
        reason:
            'a request whose credential cannot be read never leaves the device',
      );

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a base map\'s source the style names by its TileJSON is credited by its TileJSON',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_credited'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(client, origin.origin.resolve('/styles/credited.json'));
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
      expect(ready.isCompleted, isTrue);
      await _pumpUntil(tester, () => map.credits.contains(_Origin.osmCredit));
      expect(
        map.credits,
        unorderedEquals([
          '<a href="https://mountaya.com/" target="_blank">&copy; Mountaya</a>',
          _Origin.osmCredit,
        ]),
        reason: 'the TileJSON was asked for: ${origin.sentTo('/sources/')}',
      );

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a style redirected to another host is fetched there with no credential',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_redirect'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(client, origin.origin.resolve('/styles/redirect.json'));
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
        reason: 'the style the redirect names is drawn',
      );

      expect(
        origin.sentTo('/styles/redirect.json').single['x-api-key'],
        'pk_device_redirect',
      );
      final landed = origin.sentTo('/landing/style.json').single;
      expect(landed.containsKey('x-api-key'), isFalse);
      expect(landed.containsKey('x-mountaya-client'), isFalse);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a style that cannot be reached gives the map back the one it showed',
    (tester) async {
      final origin = await _Origin.start();
      // A port nothing listens on: the request fails with no answer, as it does offline.
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final gone = Uri.parse(
        'http://127.0.0.1:${closed.port}/styles/gone.json',
      );
      await closed.close();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_offline'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final shown = origin.origin.resolve('/styles/shown.json');
      final map = _map(client, shown);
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
      expect(ready.isCompleted, isTrue);

      map.setStyle(gone);
      // Well within the surface's own deadline: the platform's failure is what gives it back.
      await _pumpUntil(tester, () => map.state.style == shown, turns: 150);
      expect(map.state.style, shown);
      expect(
        events.whereType<MapEventFailure>().map((event) => event.url),
        contains('$gone'),
      );

      // The content drawn before is drawn again on the style shown.
      _drawZones(map, origin.origin);
      await _pumpUntil(
        tester,
        () => origin.sentTo('/v1/tiles/zones/').isNotEmpty,
      );
      expect(origin.sentTo('/v1/tiles/zones/'), isNotEmpty);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a visitor\'s cookies that moved are read again at the refusal they caused, which is not '
    'told, and reach the next tiles',
    (tester) async {
      final origin = await _Origin.start()
        ..acceptedCookie = 'visitor=1';
      var visitor = 'visitor=1';
      final client = Mountaya(
        credential: Credential.share(
          token: 'share_device',
          cookies: (_) => visitor,
        ),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(client, origin.origin.resolve('/styles/shared.json'));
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
      _drawZones(map, origin.origin);
      await _pumpUntil(
        tester,
        () => origin.tiles.any((tile) => tile.$2 == HttpStatus.ok),
      );
      expect(origin.tiles.first.$1, 'visitor=1');

      // The visitor's session moves on: the server takes the new cookie alone, and nothing has
      // read it yet, so the next tiles leave with the old one and are refused.
      visitor = 'visitor=2';
      origin.acceptedCookie = 'visitor=2';
      map.jump(const CameraTarget(zoom: 4));
      await _pumpUntil(
        tester,
        () => origin.tiles.any((tile) => tile.$2 == HttpStatus.unauthorized),
      );
      await _pumpUntil(tester, () => false, turns: 10);

      // The refusal had the cookie read again: the tiles a move asks for next carry it.
      map.jump(const CameraTarget(zoom: 6));
      await _pumpUntil(
        tester,
        () => origin.tiles.any(
          (tile) => tile.$1 == 'visitor=2' && tile.$2 == HttpStatus.ok,
        ),
      );
      expect(
        origin.tiles.any(
          (tile) => tile.$1 == 'visitor=2' && tile.$2 == HttpStatus.ok,
        ),
        isTrue,
      );
      expect(
        events.whereType<MapEventAccessRefused>(),
        isEmpty,
        reason: 'a refusal of a cookie the map no longer sends is not told',
      );
      expect(map.state.isAccessRequired, isFalse);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a style redirected before it is refused, on its own host and to another, is told once, as '
    'a refusal of the address the map asked for, and never as an error, the style shown given '
    'back ending no refusal',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_refused'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final shown = origin.origin.resolve('/styles/shown.json');
      final map = _map(client, shown);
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
      expect(ready.isCompleted, isTrue);

      final here = origin.origin.resolve('/styles/refused-here.json');
      final away = origin.origin.resolve('/styles/refused-away.json');
      for (final style in [here, away]) {
        map.setStyle(style);
        await _pumpUntil(
          tester,
          () =>
              events.whereType<MapEventAccessRefused>().any(
                (refusal) => refusal.url == '$style',
              ) &&
              map.state.style == shown,
        );
        final sent = [
          for (final (host, path, _) in origin.requests) '$host $path',
        ];
        expect(
          map.state.style,
          shown,
          reason:
              'the style shown is given back once $style is refused: told '
              '$events, the server sent $sent',
        );
        // The style shown loads again, given back, which answers nothing as it loads: the
        // refused style's refusal stands until a style the map asks for loads.
        expect(map.state.isAccessRequired, isTrue);
      }
      // Past both styles' deadlines: what a refused style tells, it tells once.
      await _pumpUntil(tester, () => false, turns: 320);
      expect(
        [
          for (final refusal in events.whereType<MapEventAccessRefused>())
            (refusal.status, refusal.url),
        ],
        [
          (HttpStatus.unauthorized, '$here'),
          (HttpStatus.unauthorized, '$away'),
        ],
        reason:
            'each refusal names the style asked for, not where its redirect led',
      );
      expect(events.whereType<MapEventFailure>(), isEmpty);
      expect(events.whereType<MapEventAccessRestored>(), isEmpty);
      expect(map.state.isAccessRequired, isTrue);
      expect(origin.sentTo('/landing/refused.json'), isNotEmpty);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a tile redirected before it is refused names its source, whose tile received ends the '
    'refusal',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_moved'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(client, origin.origin.resolve('/styles/moved.json'));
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
      _drawZones(map, origin.origin, id: 'moved');
      await _pumpUntil(
        tester,
        () => events.whereType<MapEventAccessRefused>().isNotEmpty,
      );
      final refused = events.whereType<MapEventAccessRefused>().toList();
      expect(refused, isNotEmpty);
      for (final refusal in refused) {
        expect(refusal.status, HttpStatus.unauthorized);
        expect(
          refusal.url,
          startsWith('${origin.origin}/v1/tiles/moved/'),
          reason:
              'a refusal names the tile asked for, under its source\'s templates',
        );
      }
      expect(events.whereType<MapEventFailure>(), isEmpty);
      expect(map.state.isAccessRequired, isTrue);

      // A tile of the source received ends its refusal, which one naming no source would outlast,
      // since no style loads again here.
      origin.movedStatus = HttpStatus.ok;
      map.jump(const CameraTarget(zoom: 4));
      await _pumpUntil(tester, () => !map.state.isAccessRequired);
      expect(map.state.isAccessRequired, isFalse);
      expect(events.whereType<MapEventAccessRestored>(), hasLength(1));

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'a visitor\'s cookie cleared while a tile is on its way is not carried by the tile\'s '
    'redirect to another host, nor is the share token',
    (tester) async {
      final origin = await _Origin.start()
        ..tileStatus = HttpStatus.unauthorized;
      String? visitor = 'visitor=1';
      final client = Mountaya(
        credential: Credential.share(
          token: 'share_device_cookie',
          cookies: (_) => visitor,
        ),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(
        client,
        origin.origin.resolve('/styles/cookie.json'),
        zoom: 0,
      );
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
      expect(ready.isCompleted, isTrue);

      // The slow source's tiles leave with the visitor's cookie, and the server holds them.
      _drawZones(map, origin.origin, id: 'slow');
      await _pumpUntil(
        tester,
        () => origin.sentTo('/v1/tiles/slow/').isNotEmpty,
      );
      expect(origin.sentTo('/v1/tiles/slow/'), isNotEmpty);
      for (final headers in origin.sentTo('/v1/tiles/slow/')) {
        expect(headers['cookie'], 'visitor=1');
      }

      // The visitor's cookie is cleared, and a refusal has the rules read again: the hook holds
      // rules that set no cookie by the time the held tiles are redirected.
      // The zones' refusals are answered, heard a frame later, and their batch's read hands the
      // hook the rules again; two seconds cover the channel both ways.
      visitor = null;
      _drawZones(map, origin.origin);
      await _pumpUntil(tester, () => origin.tiles.isNotEmpty);
      expect(origin.tiles, isNotEmpty);
      await _pumpUntil(tester, () => false, turns: 20);

      origin.slowGate.complete();
      await _pumpUntil(
        tester,
        () => origin.sentTo('/landing/slow/').isNotEmpty,
      );
      final landed = origin.sentTo('/landing/slow/');
      expect(
        landed,
        isNotEmpty,
        reason: 'the held tiles are redirected to the other host',
      );
      for (final headers in landed) {
        expect(headers.containsKey('cookie'), isFalse, reason: '$headers');
        expect(
          headers.containsKey('x-share-token'),
          isFalse,
          reason: '$headers',
        );
        expect(
          headers.containsKey('x-mountaya-client'),
          isFalse,
          reason: '$headers',
        );
      }

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'an overlay the server stamps is asked by MapLibre for the instant pinned, its source built '
    'again under its layer, and from its own addresses once none is pinned',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_instant'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      final map = _map(client, origin.origin.resolve('/styles/instant.json'));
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
      expect(ready.isCompleted, isTrue);

      const pinned = '2026-03-14T09:00:00.000Z';
      // The tiles asked from the first one carrying [stamp] on, once the map settled.
      Future<List<String?>> askedFrom(String? stamp) async {
        await _pumpUntil(tester, () => origin.forecastTiles.contains(stamp));
        for (var turn = 0; turn < 10; turn += 1) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final first = origin.forecastTiles.indexOf(stamp);
        return first < 0 ? const [] : origin.forecastTiles.sublist(first);
      }

      await map.setOverlay('forecast');
      final drawn = await askedFrom(null);
      expect(drawn, isNotEmpty);
      expect(drawn, everyElement(isNull));

      origin.forecastTiles.clear();
      await map.setInstant(DateTime.utc(2026, 3, 14, 9));
      final stamped = await askedFrom(pinned);
      expect(
        stamped,
        isNotEmpty,
        reason: 'MapLibre asks the stamped addresses',
      );
      expect(
        stamped,
        everyElement(pinned),
        reason:
            'no tile is asked at its own address once the source is built again',
      );
      expect(map.state.layers.map((layer) => layer.id), ['forecast-fills']);

      origin.forecastTiles.clear();
      await map.setInstant(null);
      final own = await askedFrom(null);
      expect(own, isNotEmpty, reason: 'MapLibre asks the own addresses again');
      expect(own, everyElement(isNull));

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );

  testWidgets(
    'maps shown and let go while their tiles are on their way leave the hook\'s session '
    'usable, and the app running',
    (tester) async {
      final origin = await _Origin.start();
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_device_release'),
        baseUrls: BaseUrls(tiles: origin.origin),
      );
      // Each round lets go of the last live map while MapLibre still asks for its tiles, which a
      // session invalidated as it let go would refuse, on a thread of MapLibre's, by ending the app.
      for (var round = 0; round < 8; round += 1) {
        final map = _map(
          client,
          origin.origin.resolve('/styles/round-$round.json'),
        );
        final ready = Completer<void>();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MapView(
              key: ValueKey(round),
              engine: map,
              onReady: (_) {
                if (!ready.isCompleted) ready.complete();
              },
            ),
          ),
        );
        await _pumpUntil(tester, () => ready.isCompleted);
        final asked = origin.sentTo('/v1/tiles/zones/').length;
        _drawZones(map, origin.origin);
        await _pumpUntil(
          tester,
          () => origin.sentTo('/v1/tiles/zones/').length > asked,
        );
        await tester.pumpWidget(const SizedBox());
        map.close();
      }

      // A map shown after them signs its requests and hears their answers.
      final map = _map(client, origin.origin.resolve('/styles/after.json'));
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
      expect(ready.isCompleted, isTrue);
      expect(
        origin.sentTo('/styles/after.json').single['x-api-key'],
        'pk_device_release',
      );

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
      await origin.close();
    },
  );
}
