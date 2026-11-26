import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show
        CameraPosition,
        LatLng,
        MapLibreMapController,
        MapLibrePlatform,
        OnPlatformViewCreatedCallback;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/seams/pigeon/messages.g.dart';
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        CameraPose,
        ElementTokens,
        GeoJsonFeatureCollection,
        HexColor,
        LayerRank,
        ThemeScheme,
        ThemeToken,
        themeTokenValue;

/// `maplibre_gl`'s platform for a map drawn nowhere, recording each call.
final class _Platform extends MapLibrePlatform {
  final List<String> calls = [];

  /// Every call no member of this platform answers, in order.
  final List<Invocation> invocations = [];

  /// The options the map was made with, then each change of them, in order.
  final List<Map<String, dynamic>> options = [];
  bool _created = false;

  @override
  Widget buildView(
    Map<String, dynamic> creationParams,
    OnPlatformViewCreatedCallback onPlatformViewCreated,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
  ) {
    if (!_created) {
      _created = true;
      if (creationParams['options'] case final Map<String, dynamic> made) {
        options.add(made);
      }
      scheduleMicrotask(() => onPlatformViewCreated(1));
    }
    return const SizedBox.expand();
  }

  @override
  Future<CameraPosition?> updateMapOptions(
    Map<String, dynamic> optionsUpdate,
  ) async {
    options.add(optionsUpdate);
    return null;
  }

  /// The bounds the camera's target was last held within, `[[south, west], [north, east]]`.
  List<List<double>>? get targetBounds {
    for (final made in options.reversed) {
      if (made['cameraTargetBounds'] case [final List<Object?> bounds]) {
        return [
          for (final corner in bounds)
            [for (final degrees in corner as List<Object?>) degrees as double],
        ];
      }
    }
    return null;
  }

  /// The zoom window the map was last held to, `[floor, ceiling]`.
  List<Object?>? get zoomWindow {
    for (final made in options.reversed) {
      if (made['minMaxZoomPreference'] case final List<Object?> window) {
        return window;
      }
    }
    return null;
  }

  @override
  Future<void> setStyle(String styleString) async =>
      calls.add('style $styleString');

  @override
  Future<String?> getStyle() async => '{"version":8,"sources":{},"layers":[]}';

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = '${invocation.memberName}'.replaceAll(
      RegExp(r'^Symbol\("|"\)$'),
      '',
    );
    invocations.add(invocation);
    return switch (name) {
      'moveCamera' || 'animateCamera' => Future<bool?>.value(true),
      'easeCamera' => Future<bool>.value(true),
      'queryRenderedFeatures' ||
      'querySourceFeatures' => Future<List<Object?>>.value(const []),
      'updateMapOptions' => Future<CameraPosition?>.value(),
      _ => Future<void>.value(),
    };
  }
}

/// A session source whose snapshot a test moves.
final class _Sessions implements SessionTokenSource {
  final StreamController<SessionSnapshot> _changes =
      StreamController<SessionSnapshot>.broadcast(sync: true);

  @override
  SessionSnapshot snapshot = const SessionSnapshot(token: 'sess_one');

  @override
  Stream<SessionSnapshot> subscribe() => _changes.stream;

  void move(SessionSnapshot next) {
    snapshot = next;
    _changes.add(next);
  }
}

/// MapLibre's request hook as the plugin's native side holds it: each set of
/// rules handed over is recorded in [log], as `rules` and the first rule's
/// headers, and every other call of the hook's is answered.
void _hookInto(List<String> log) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const host = 'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestHostApi';
  const channels = [
    BasicMessageChannel<Object?>(
      '$host.setRules',
      MapRequestHostApi.pigeonChannelCodec,
    ),
    BasicMessageChannel<Object?>(
      '$host.release',
      MapRequestHostApi.pigeonChannelCodec,
    ),
    BasicMessageChannel<Object?>(
      '$host.releaseAll',
      MapRequestHostApi.pigeonChannelCodec,
    ),
  ];
  for (final channel in channels) {
    messenger.setMockDecodedMessageHandler<Object?>(channel, (message) async {
      if (message case [
        final int _,
        final int _,
        final List<Object?> rules,
        final List<Object?> _,
      ]) {
        final first = rules.cast<MapHeaderRuleMessage>().first;
        log.add('rules ${jsonEncode(first.headers)}');
      }
      return const <Object?>[];
    });
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
    );
  }
}

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: TapRegionSurface(child: child),
);

Future<void> _settle(WidgetTester tester) async {
  for (var turn = 0; turn < 4; turn += 1) {
    await tester.pump();
  }
}

void main() {
  group('on the host, with no MapLibre platform', () {
    testWidgets('the engine draws on a scripted surface, taps reach the app', (
      tester,
    ) async {
      expect(MapLibrePlatform.isRegistered, isFalse);
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client)
        ..addMarker(
          const MapMarker(id: 'hut', position: [50, 50], label: 'Refuge'),
        );
      final taps = <MapTap>[];
      await tester.pumpWidget(_host(MapView(engine: map, onTap: taps.add)));
      expect(map.deviceGeolocation, isA<DeviceGeolocation>());
      // The view's scripted surface projects a position as its point.
      expect(map.project([50, 50]), [50, 50]);

      final surface = ScriptedMapSurface(map);
      surface.tap([50, 50], [50, 50]);
      await _settle(tester);
      expect(taps.single.marker, 'hut');
      expect(find.text('Refuge'), findsOneWidget);
      surface.tap([300, 300], [10, 10]);
      await _settle(tester);
      expect(find.text('Refuge'), findsNothing);

      await tester.tap(find.byType(GestureDetector).last);
      await _settle(tester);
      expect(find.text('© Mountaya'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets(
      'the credits open as a sheet whose link opens, Escape closing',
      (tester) async {
        const codec = StandardMessageCodec();
        const channel =
            'dev.flutter.pigeon.mountaya_elements_flutter.LinkHostApi.openUrl';
        final opened = <Object?>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMessageHandler(channel, (message) async {
          opened.add((codec.decodeMessage(message) as List<Object?>).single);
          return codec.encodeMessage([true]);
        });
        addTearDown(() => messenger.setMockMessageHandler(channel, null));
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((_) async => http.Response('{}', 404)),
        );
        final map = MapEngine(client);
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xff1c7ed6),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            home: MapView(engine: map),
          ),
        );
        await tester.tap(find.bySemanticsLabel('© Mountaya'));
        await _settle(tester);
        expect(find.text('© Mountaya'), findsOneWidget);
        await tester.tap(find.text('© Mountaya'));
        await _settle(tester);
        expect(opened, ['https://mountaya.com/']);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _settle(tester);
        expect(find.text('© Mountaya'), findsNothing);
        await tester.pumpWidget(const SizedBox());
        map.close();
        unawaited(client.close());
      },
    );

    testWidgets(
      'a marker\'s label stands to its left in a right-to-left layout',
      (tester) async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((_) async => http.Response('{}', 404)),
        );
        final map = MapEngine(client)
          ..addMarker(
            const MapMarker(id: 'hut', position: [120, 40], label: 'Refuge'),
          );
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.rtl,
            child: TapRegionSurface(child: MapView(engine: map)),
          ),
        );
        // The view's scripted surface projects a position as its point.
        ScriptedMapSurface(map).tap([120, 40], [120, 40]);
        await _settle(tester);
        expect(tester.getTopRight(find.text('Refuge')).dx, lessThan(120));
        await tester.pumpWidget(const SizedBox());
        map.close();
        unawaited(client.close());
      },
    );

    testWidgets(
      'a marker\'s label stands only while its point is on the map, never '
      'held at the edge without its pin',
      (tester) async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient((_) async => http.Response('{}', 404)),
        );
        final map = MapEngine(client)
          ..addMarker(
            const MapMarker(id: 'hut', position: [120, 40], label: 'Refuge'),
          );
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: TapRegionSurface(child: MapView(engine: map)),
          ),
        );
        // The view's scripted surface projects a position as its point.
        ScriptedMapSurface(map).tap([120, 40], [120, 40]);
        await _settle(tester);
        expect(find.text('Refuge'), findsOneWidget);

        // Its point above the map's top edge.
        map.editMarker('hut', position: [120, -40]);
        await _settle(tester);
        expect(find.text('Refuge'), findsNothing);

        map.editMarker('hut', position: [120, 40]);
        await _settle(tester);
        expect(find.text('Refuge'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        map.close();
        unawaited(client.close());
      },
    );

    testWidgets('a control\'s move jumps where the reader turned animations '
        'off', (tester) async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client);
      Widget view({required bool disableAnimations}) => MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: _host(MapView(engine: map)),
      );
      await tester.pumpWidget(view(disableAnimations: true));
      final surface = ScriptedMapSurface(map);
      map.zoomIn();
      await tester.pumpWidget(view(disableAnimations: false));
      map.zoomIn();
      expect(
        [for (final move in surface.moves) move.motion.kind],
        [CameraMotionKind.jump, CameraMotionKind.ease],
      );
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('the view hands the engine the device\'s location services '
        'where it holds none, and a locate reads the app\'s own', (
      tester,
    ) async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      expect(map.geolocation, isA<InertGeolocation>());
      expect(map.deviceGeolocation, isA<DeviceGeolocation>());
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('the credit button names a credit the map gains after it is '
        'shown, as its open sheet lists it', (tester) async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client);
      await tester.pumpWidget(_host(MapView(engine: map)));
      expect(find.bySemanticsLabel('© Mountaya'), findsOneWidget);

      map
        ..addSource(
          MapSource.geoJson(
            id: 'club',
            data: GeoJsonFeatureCollection(const []),
            attribution: '© Club',
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'club-line',
            type: tile_schema.TileLayerType.line,
            source: 'club',
            rank: LayerRank.itineraryLine.rank,
          ),
        );
      await _settle(tester);
      expect(find.bySemanticsLabel('© Mountaya, © Club'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('© Mountaya, © Club'));
      await _settle(tester);
      expect(find.text('© Club'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('a credit whose character reference names no character is '
        'shown as it was written', (tester) async {
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client)
        ..addSource(
          MapSource.geoJson(
            id: 'club',
            data: GeoJsonFeatureCollection(const []),
            attribution:
                '&#x110000; &#1114112; &#xD800; &#57343; Club &#x1F3D4; '
                '&#99999999999999999999;',
          ),
        )
        ..addLayer(
          MapLayer(
            id: 'club-line',
            type: tile_schema.TileLayerType.line,
            source: 'club',
            rank: LayerRank.itineraryLine.rank,
          ),
        );
      await tester.pumpWidget(_host(MapView(engine: map)));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(GestureDetector).last);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.text(
          '&#x110000; &#1114112; &#xD800; &#57343; Club \u{1F3D4} '
          '&#99999999999999999999;',
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });
  });

  group('over a MapLibre platform', () {
    final standing = MapLibrePlatform.createInstance;

    testWidgets('the request hook holds the rules before the style, and '
        'again on a new token alone', (tester) async {
      final platform = _Platform();
      MapLibrePlatform.createInstance = () => platform;
      addTearDown(() => MapLibrePlatform.createInstance = standing);
      _hookInto(platform.calls);
      final sessions = _Sessions();
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.source(sessions),
        ),
        language: 'fr',
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(
        client,
        style: Uri.parse('https://tiles.mountaya.com/styles/topo.json'),
      );
      MapLibreMapController? ready;
      final taps = <MapTap>[];
      await tester.pumpWidget(
        _host(
          MapView(
            engine: map,
            onReady: (controller) => ready = controller,
            onTap: taps.add,
          ),
        ),
      );
      await _settle(tester);
      expect(platform.calls, [
        'rules {"X-API-Key":"pk_test_abc",'
            '"X-Session-Token":"sess_one","Accept-Language":"fr",'
            '"X-Mountaya-Client":"$clientIdentity"}',
      ]);

      // The empty style the map is built on loads, then the engine's.
      platform.onMapStyleLoadedPlatform(null);
      await _settle(tester);
      expect(
        platform.calls.last,
        'style https://tiles.mountaya.com/styles/topo.json',
      );
      expect(ready, isNull);
      platform.onMapStyleLoadedPlatform(null);
      await _settle(tester);
      expect(ready, isNotNull);

      sessions.move(const SessionSnapshot(token: 'sess_two'));
      sessions.move(const SessionSnapshot(token: 'sess_two', userId: 'u'));
      await _settle(tester);
      expect(
        platform.calls.where((call) => call.startsWith('rules')),
        hasLength(2),
      );
      expect(platform.calls.last, contains('"X-Session-Token":"sess_two"'));

      platform.onMapClickPlatform({
        'point': const math.Point<double>(10, 20),
        'latLng': const LatLng(45.8, 6.8),
      });
      await _settle(tester);
      expect(taps.single.point, [10, 20]);
      expect(taps.single.position[1], closeTo(45.8, 1e-9));

      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('a hovering mouse asks MapLibre nothing until the app listens '
        'to the engine\'s events, the view reading its own taps apart', (
      tester,
    ) async {
      final platform = _Platform();
      MapLibrePlatform.createInstance = () => platform;
      addTearDown(() => MapLibrePlatform.createInstance = standing);
      _hookInto(platform.calls);
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client);
      await tester.pumpWidget(_host(MapView(engine: map)));
      await _settle(tester);
      // The empty style the map is built on loads; the engine names none.
      platform.onMapStyleLoadedPlatform(null);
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
        );
      await _settle(tester);
      int queries() => platform.invocations
          .where((call) => call.memberName == #queryRenderedFeatures)
          .length;

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(10, 10));
      await mouse.moveTo(const Offset(200, 150));
      await _settle(tester);
      expect(queries(), 0);

      final hovers = <MapEventFeatureHover>[];
      final listening = map.events().listen((event) {
        if (event is MapEventFeatureHover) hovers.add(event);
      });
      await mouse.moveTo(const Offset(300, 200));
      await _settle(tester);
      expect(queries(), 1);
      expect(hovers, hasLength(1));

      // The cancel runs in the test's fake zone, where awaiting it would wait on a pump the body
      // is not making.
      unawaited(listening.cancel());
      await mouse.moveTo(const Offset(400, 250));
      await _settle(tester);
      expect(queries(), 1);
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('the pan lock holds what the screen shows as the camera moves', (
      tester,
    ) async {
      final platform = _Platform();
      MapLibrePlatform.createInstance = () => platform;
      addTearDown(() => MapLibrePlatform.createInstance = standing);
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      _hookInto(platform.calls);
      final map = MapEngine(client);
      await tester.pumpWidget(_host(MapView(engine: map)));
      await _settle(tester);
      expect(platform.targetBounds, isNull);

      const lock = [6.7, 45.8, 7.0, 46.0];
      map.setMaxBounds(lock);
      await _settle(tester);
      platform.onCameraMovePlatform(
        const CameraPosition(target: LatLng(45.9, 6.85), zoom: 12),
      );
      await _settle(tester);
      final atTwelve = platform.targetBounds ?? const <List<double>>[];
      expect(atTwelve, hasLength(2));
      final [south, west] = atTwelve[0];
      final [north, east] = atTwelve[1];
      // The target is held off the lock's edges by what the screen shows past it.
      expect(west, greaterThan(lock[0]));
      expect(east, lessThan(lock[2]));
      expect(south, greaterThan(lock[1]));
      expect(north, lessThan(lock[3]));
      // The floor is raised to where the screen fits within the lock.
      final floor = platform.zoomWindow?.first as double? ?? 0;
      expect(floor, greaterThan(0));

      platform.onCameraMovePlatform(
        const CameraPosition(target: LatLng(45.9, 6.85), zoom: 14),
      );
      await _settle(tester);
      final closer = platform.targetBounds ?? const <List<double>>[];
      expect(closer, hasLength(2));
      final closerWest = closer[0][1];
      final closerEast = closer[1][1];
      // Closer in, the screen shows less, so the target reaches nearer the edges.
      expect(closerWest, lessThan(west));
      expect(closerEast, greaterThan(east));

      map.setMaxBounds(null);
      await _settle(tester);
      expect(platform.options.last['cameraTargetBounds'], [null]);
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('the camera at rest is handed on after every move, the '
        'app\'s too, and no frame of one is', (tester) async {
      final platform = _Platform();
      MapLibrePlatform.createInstance = () => platform;
      addTearDown(() => MapLibrePlatform.createInstance = standing);
      _hookInto(platform.calls);
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client);
      final rested = <CameraPose>[];
      await tester.pumpWidget(
        _host(MapView(engine: map, onCameraChanged: rested.add)),
      );
      await _settle(tester);

      platform
        ..onCameraMovePlatform(
          const CameraPosition(target: LatLng(45.9, 6.85), zoom: 12),
        )
        ..onCameraMovePlatform(
          const CameraPosition(target: LatLng(45.91, 6.86), zoom: 12.5),
        );
      await _settle(tester);
      expect(rested, isEmpty);
      platform.onCameraIdlePlatform(null);
      await _settle(tester);
      expect([for (final camera in rested) camera.zoom], [12.5]);
      expect(map.state.camera.zoom, 12.5);

      map.jump(const CameraTarget(zoom: 14));
      platform
        ..onCameraMovePlatform(
          const CameraPosition(target: LatLng(45.91, 6.86), zoom: 14),
        )
        ..onCameraIdlePlatform(null);
      await _settle(tester);
      expect([for (final camera in rested) camera.zoom], [12.5, 14]);
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });

    testWidgets('a marker naming no colour is drawn in the accent of the '
        'scheme in force, a new one drawing every pin again', (tester) async {
      final platform = _Platform();
      MapLibrePlatform.createInstance = () => platform;
      addTearDown(() => MapLibrePlatform.createInstance = standing);
      _hookInto(platform.calls);
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_abc'),
        httpClient: MockClient((_) async => http.Response('{}', 404)),
      );
      final map = MapEngine(client);
      // A host's tokens, its accent another under each scheme.
      final tokens = ElementTokens.standard.copyWith(
        accent: const ThemeToken(
          light: HexColor(hex: '#1c7ed6'),
          dark: HexColor(hex: '#e64980'),
        ),
      );
      Widget view(ThemeScheme scheme) => MountayaScope(
        tokens: tokens,
        scheme: scheme,
        child: _host(MapView(engine: map)),
      );
      Object? pin() {
        for (final call in platform.invocations.reversed) {
          if (call.memberName == #setGeoJsonSource &&
              call.positionalArguments.first == 'mountaya-renderer-markers') {
            return switch (call.positionalArguments[1]) {
              {'features': [{'properties': {'image': final image}}]} => image,
              _ => null,
            };
          }
        }
        return null;
      }

      String pinIn(ThemeScheme scheme) {
        final accent = themeTokenValue(tokens.accent, scheme);
        return 'mountaya-renderer-pin-${accent.hex}-.';
      }

      expect(pinIn(ThemeScheme.dark), isNot(pinIn(ThemeScheme.light)));

      await tester.pumpWidget(view(ThemeScheme.dark));
      await _settle(tester);
      // The empty style the map is built on loads; the engine names none.
      platform.onMapStyleLoadedPlatform(null);
      await _settle(tester);
      map.addMarker(const MapMarker(id: 'hut', position: [6.86, 45.83]));
      await _settle(tester);
      expect(pin(), pinIn(ThemeScheme.dark));

      await tester.pumpWidget(view(ThemeScheme.light));
      await _settle(tester);
      expect(pin(), pinIn(ThemeScheme.light));
      await tester.pumpWidget(const SizedBox());
      map.close();
      unawaited(client.close());
    });
  });
}
