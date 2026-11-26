import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_surface.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: TapRegionSurface(
    child: Overlay(initialEntries: [OverlayEntry(builder: (_) => child)]),
  ),
);

/// Pumps the frames a map's view and a stack over it take to agree on the
/// map's space: the view measures the map after a frame and tells its engine,
/// which the stack reads in the next.
Future<void> _settle(WidgetTester tester) async {
  for (var turn = 0; turn < 4; turn += 1) {
    await tester.pump();
  }
}

/// A host whose child the test replaces, as a parent rebuilding hands the stack
/// a new widget: the overlay reads its entries once, so the entry follows
/// [child].
Widget _rebuilding(ValueNotifier<Widget> child) => _host(
  ValueListenableBuilder<Widget>(
    valueListenable: child,
    builder: (_, current, _) => current,
  ),
);

/// A client answering every request with a 404, counting the reads of the
/// layers catalogue.
Mountaya _refusingCatalogue(List<Uri> reads) => Mountaya(
  credential: Credential.publishable(key: 'pk_test_abc'),
  httpClient: MockClient((request) async {
    if (request.url.path == '/v1/tile-layers') reads.add(request.url);
    return http.Response('{}', 404);
  }),
);

/// An app holding the panel open itself, setting its state from each change
/// the stack tells it.
final class _HoistedPanel extends StatefulWidget {
  const _HoistedPanel({required this.map, required this.told});

  final MapEngine map;
  final List<MapPanel?> told;

  @override
  State<_HoistedPanel> createState() => _HoistedPanelState();
}

final class _HoistedPanelState extends State<_HoistedPanel> {
  MapPanel? _open;

  void open(MapPanel? panel) => setState(() => _open = panel);

  @override
  Widget build(BuildContext context) => MapControls(
    map: widget.map,
    preferences: true,
    openPanel: _open,
    onOpenPanelChanged: (panel) {
      widget.told.add(panel);
      setState(() => _open = panel);
    },
  );
}

void main() {
  group('the layers selection', () {
    testWidgets('asks nothing more of a failed catalogue on a rebuild', (
      tester,
    ) async {
      final reads = <Uri>[];
      final client = _refusingCatalogue(reads);
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final child = ValueNotifier<Widget>(MapControls(map: map, layers: true));
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      expect(reads, hasLength(1));
      for (var rebuild = 0; rebuild < 3; rebuild += 1) {
        child.value = MapControls(map: map, layers: true);
        await tester.pump();
        await tester.pump();
      }
      expect(reads, hasLength(1));
      child.dispose();
      map.close();
      unawaited(client.close());
    });

    testWidgets('asks again once the toggle comes back, keeping it meanwhile', (
      tester,
    ) async {
      final reads = <Uri>[];
      final client = _refusingCatalogue(reads);
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final child = ValueNotifier<Widget>(MapControls(map: map, layers: true));
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      expect(reads, hasLength(1));
      child.value = MapControls(map: map, layers: false);
      await tester.pump();
      await tester.pump();
      expect(reads, hasLength(1));
      child.value = MapControls(map: map, layers: true);
      await tester.pump();
      await tester.pump();
      expect(reads, hasLength(2));
      child.dispose();
      map.close();
      unawaited(client.close());
    });

    testWidgets('reads the catalogue of a map handed in place of another', (
      tester,
    ) async {
      final reads = <Uri>[];
      final client = _refusingCatalogue(reads);
      final first = MapEngine(client, geolocation: const InertGeolocation());
      final second = MapEngine(client, geolocation: const InertGeolocation());
      final child = ValueNotifier<Widget>(
        MapControls(map: first, layers: true),
      );
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      expect(reads, hasLength(1));
      child.value = MapControls(map: second, layers: true);
      await tester.pump();
      await tester.pump();
      expect(reads, hasLength(2));
      child.dispose();
      first.close();
      second.close();
      unawaited(client.close());
    });
  });

  testWidgets('the layers panel shows the pictures and offers the time the '
      'stack is handed, and neither by default', (tester) async {
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    ImageProvider<Object>? thumbnail(LayersPanelChoice choice, String slug) =>
        null;
    final stack = ValueNotifier<Widget>(
      MapControls(
        map: map,
        layers: true,
        openPanel: MapPanel.layers,
        thumbnail: thumbnail,
        offersTime: true,
      ),
    );
    addTearDown(stack.dispose);
    await tester.pumpWidget(_rebuilding(stack));
    await tester.pump();
    await tester.pump();
    final offered = tester.widget<LayersPanel>(find.byType(LayersPanel));
    expect(offered.thumbnail, same(thumbnail));
    expect(offered.offersTime, isTrue);
    expect(find.text('Time'), findsOneWidget);

    stack.value = MapControls(
      map: map,
      layers: true,
      openPanel: MapPanel.layers,
    );
    await tester.pump();
    await tester.pump();
    final plain = tester.widget<LayersPanel>(find.byType(LayersPanel));
    expect(plain.thumbnail, isNull);
    expect(plain.offersTime, isFalse);
    expect(find.text('Time'), findsNothing);
    map.close();
    unawaited(client.close());
  });

  testWidgets('a panel the app hands is opened and not told back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final told = <MapPanel?>[];
    await tester.pumpWidget(_host(_HoistedPanel(map: map, told: told)));
    tester
        .state<_HoistedPanelState>(find.byType(_HoistedPanel))
        .open(MapPanel.preferences);
    // The frame the app's change builds in shows the panel once it is built.
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Metric'), findsOneWidget);
    expect(told, isEmpty);

    // A press still tells the app, which hands the panel back closed. The open panel is a route
    // named for its toggle, so the press is on the button.
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.button == true &&
            widget.properties.label == 'Preferences',
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Metric'), findsNothing);
    expect(told, [null]);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('a stack stating nothing shows what an embed shows', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    ScriptedMapSurface(map);
    final child = ValueNotifier<Widget>(MapControls(map: map));
    await tester.pumpWidget(_rebuilding(child));

    // With nothing stated: the zoom, the compass, the layers toggle and the
    // preferences toggle stand, and neither the points of interest nor
    // geolocate.
    expect(find.byType(ZoomControl), findsOneWidget);
    expect(find.byType(CompassControl), findsOneWidget);
    expect(find.bySemanticsLabel('Layers'), findsOneWidget);
    expect(find.bySemanticsLabel('Preferences'), findsOneWidget);
    expect(find.byType(GeolocateControl), findsNothing);
    expect(find.bySemanticsLabel('Points of interest'), findsNothing);

    child.value = MapControls(map: map, zoom: false, geolocate: true);
    await tester.pump();
    expect(find.byType(ZoomControl), findsNothing);
    expect(find.byType(GeolocateControl), findsOneWidget);
    child.dispose();
    map.close();
    unawaited(client.close());
  });

  testWidgets('a panel lays out against the map, not the screen it sits in', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1024, 768)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    ScriptedMapSurface(map);
    // A map 500 by 300 in a window 1024 by 768: narrow, so its panel fills
    // it, and short, so its panel ends at the map's bottom edge rather than
    // the window's.
    const mapRect = Rect.fromLTWH(200, 100, 500, 300);
    await tester.pumpWidget(
      _host(
        Stack(
          children: [
            Positioned.fromRect(
              rect: mapRect,
              child: MapControls(map: map, openPanel: MapPanel.preferences),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final panel = tester.getRect(find.byType(PanelSurface));
    expect(panel.left, mapRect.left + 10);
    expect(panel.width, mapRect.width - 20);
    expect(panel.top, greaterThanOrEqualTo(mapRect.top));
    expect(panel.bottom, lessThanOrEqualTo(mapRect.bottom));
    map.close();
    unawaited(client.close());
  });

  testWidgets('the stack reads top to bottom, each control on its flag', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    ScriptedMapSurface(map);
    await tester.pumpWidget(
      _host(
        MapControls(
          map: map,
          zoom: true,
          compass: true,
          geolocate: true,
          preferences: true,
          children: [DownloadControl(onTap: () {})],
        ),
      ),
    );
    final zoom = tester.getTopLeft(find.byType(ZoomControl)).dy;
    final download = tester.getTopLeft(find.byType(DownloadControl)).dy;
    final geolocate = tester.getTopLeft(find.byType(GeolocateControl)).dy;
    final compass = tester.getTopLeft(find.byType(CompassControl)).dy;
    expect(
      zoom < download && download < geolocate && geolocate < compass,
      isTrue,
    );
    expect(tester.getTopRight(find.byType(ZoomControl)).dx, greaterThan(700));
    map.close();
    unawaited(client.close());
  });

  testWidgets('one panel is open at a time, the app\'s own among them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final opened = <MapPanel?>[];
    UnitPreferences? units;
    await tester.pumpWidget(
      _host(
        MapControls(
          map: map,
          preferences: true,
          onOpenPanelChanged: opened.add,
          onUnitPreferencesChanged: (next) => units = next,
          children: const [
            PanelControl(
              panel: MapPanel('filters'),
              label: 'Filters',
              glyph: 'controls',
              child: Text('Only open huts'),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Preferences'));
    await tester.pump();
    expect(find.text('Metric'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Filters'));
    await tester.pump();
    expect(find.text('Metric'), findsNothing);
    expect(find.text('Only open huts'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Preferences'));
    await tester.pump();
    await tester.tap(find.text('Imperial'));
    await tester.pump();
    expect(units?.length, 'imperial');
    // A press on another toggle closes the panel open, then opens its own.
    expect(opened, [
      MapPanel.preferences,
      null,
      const MapPanel('filters'),
      null,
      MapPanel.preferences,
    ]);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('a disabled stack shuts every control under it', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _host(
        MapControls(
          enabled: false,
          children: [DownloadControl(onTap: () => taps += 1)],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Download'), warnIfMissed: false);
    expect(taps, 0);
    semantics.dispose();
  });

  group('the safe area and the watermark frame', () {
    /// The window's bars: a status bar and a notch 47 high at the top and a
    /// home indicator 34 high at the bottom.
    const bars = FakeViewPadding(top: 47, bottom: 34);

    /// Has the window 800 by 600 logical pixels report [bars] as the
    /// operating system reports them, through the view's own `viewPadding`,
    /// the map drawn full bleed under them, with no keyboard standing, so
    /// its `padding` is the same.
    void reportInsets(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1
        ..viewPadding = bars
        ..viewInsets = FakeViewPadding.zero
        ..padding = bars;
      addTearDown(tester.view.reset);
    }

    /// Has the on-screen keyboard stand 300 high over the window's bottom,
    /// covering the home indicator, its `padding` derived as `dart:ui`
    /// derives it on a device, so it reads no inset at the bottom.
    void raiseKeyboard(WidgetTester tester) => tester.view
      ..viewInsets = const FakeViewPadding(bottom: 300)
      ..padding = const FakeViewPadding(top: 47);

    /// A client holding no publishable key, whose map holds the frame.
    Mountaya keyless() => Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );

    testWidgets('a stack in the top-left corner starts below it', (
      tester,
    ) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      final child = ValueNotifier<Widget>(
        MapControls(map: map, corner: MapCorner.topLeft),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();

      final frameBottom = 47 + watermarkClearance;
      final zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.top, closeTo(frameBottom + 10, 1e-9));
      expect(zoom.left, 10);

      // In the top-right corner of a wide map the stack keeps its room from
      // the safe area's edges.
      child.value = MapControls(map: map);
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(find.byType(ZoomControl)).top, 47 + 10);
      map.close();
      unawaited(client.close());
    });

    testWidgets('a stack in every corner keeps to the safe area', (
      tester,
    ) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      final child = ValueNotifier<Widget>(
        MapControls(map: map, corner: MapCorner.bottomLeft),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      expect(tester.getRect(find.byType(CompassControl)).bottom, 600 - 34 - 10);
      expect(tester.getRect(find.byType(CompassControl)).left, 10);

      child.value = MapControls(map: map, corner: MapCorner.bottomRight);
      await tester.pump();
      await tester.pump();
      final compass = tester.getRect(find.byType(CompassControl));
      expect(compass.bottom, 600 - 34 - 10);
      expect(compass.right, 800 - 10);

      // The on-screen keyboard neither adds to the safe area nor shrinks it:
      // a bottom stack stays above the home indicator the keyboard covers.
      raiseKeyboard(tester);
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(find.byType(CompassControl)), compass);
      map.close();
      unawaited(client.close());
    });

    testWidgets('a stack in a map too narrow for it and the frame stands '
        'below the frame', (tester) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      final child = ValueNotifier<Widget>(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 600,
            child: MapControls(map: map),
          ),
        ),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();

      final zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.top, closeTo(47 + watermarkClearance + 10, 1e-9));
      expect(zoom.right, 200 - 10);
      map.close();
      unawaited(client.close());
    });

    testWidgets('the frame is held from the first draw while the read waits, '
        'and released once it answers white label', (tester) async {
      reportInsets(tester);
      final lookups = <Completer<http.Response>>[];
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_stack'),
        baseUrls: BaseUrls(rest: Uri.parse('https://api-stack.test')),
        httpClient: MockClient((request) {
          if (request.url.path != '/v1/organizations/lookup') {
            return Future.value(http.Response('{}', 404));
          }
          final lookup = Completer<http.Response>();
          lookups.add(lookup);
          return lookup.future;
        }),
      );
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      final child = ValueNotifier<Widget>(
        MapControls(map: map, corner: MapCorner.topLeft),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      expect(map.state.organizationRead, OrganizationRead.waiting);
      expect(
        tester.getRect(find.byType(ZoomControl)).top,
        closeTo(47 + watermarkClearance + 10, 1e-9),
      );

      map.loadOrganization().ignore();
      await tester.pump();
      lookups.single.complete(
        http.Response(
          _whiteLabelOrganization,
          200,
          headers: const {'content-type': 'application/json'},
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(map.state.organizationRead, OrganizationRead.answered);
      expect(tester.getRect(find.byType(ZoomControl)).top, 47 + 10);
      map.close();
      unawaited(client.close());
    });

    testWidgets('a panel reaching over it stands below it', (tester) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      // A narrow map, so the panel fills its width, and no zoom pair, so its
      // toggle stands at the top, level with the frame.
      final child = ValueNotifier<Widget>(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 500,
            height: 600,
            child: MapControls(
              map: map,
              zoom: false,
              compass: false,
              openPanel: MapPanel.preferences,
            ),
          ),
        ),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await tester.pump();
      await tester.pump();

      final panel = tester.getRect(find.byType(PanelSurface));
      expect(panel.top, greaterThanOrEqualTo(47 + watermarkClearance));
      expect(panel.bottom, lessThanOrEqualTo(600 - 34));
      map.close();
      unawaited(client.close());
    });

    testWidgets('a panel opens beside its toggle inside the safe area', (
      tester,
    ) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      await tester.pumpWidget(
        _host(
          MapControls(
            map: map,
            corner: MapCorner.bottomRight,
            openPanel: MapPanel.preferences,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final toggle = tester.getRect(find.bySemanticsLabel('Preferences').first);
      final panel = tester.getRect(find.byType(PanelSurface));
      expect(panel.right, lessThanOrEqualTo(toggle.left));
      expect(panel.top, greaterThanOrEqualTo(47));
      expect(panel.bottom, lessThanOrEqualTo(600 - 34));

      // The on-screen keyboard moves neither the toggle nor its panel.
      raiseKeyboard(tester);
      await tester.pump();
      await tester.pump();
      expect(
        tester.getRect(find.bySemanticsLabel('Preferences').first),
        toggle,
      );
      expect(tester.getRect(find.byType(PanelSurface)), panel);
      map.close();
      unawaited(client.close());
    });

    testWidgets('a stack given no map holds the frame as a waiting read does, '
        'measured from the safe area of the space it is laid in', (
      tester,
    ) async {
      reportInsets(tester);
      await tester.pumpWidget(
        _host(const MapControls(corner: MapCorner.topLeft)),
      );
      await tester.pump();
      final zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.top, closeTo(47 + watermarkClearance + 10, 1e-9));
      expect(zoom.left, 10);
    });

    testWidgets("over a larger area than the map, the stack keeps to the map's "
        'own safe area and its frame, read from the view, not its own box', (
      tester,
    ) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      // The map stands below a header 120 high, clear of the status bar, and
      // the stack is laid over the whole window, the header included.
      Widget screen(MapControls stack) => Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 120),
              Expanded(child: MapView(engine: map)),
            ],
          ),
          stack,
        ],
      );
      final child = ValueNotifier<Widget>(
        screen(MapControls(map: map, corner: MapCorner.topLeft)),
      );
      addTearDown(child.dispose);
      await tester.pumpWidget(_rebuilding(child));
      await _settle(tester);

      final mark = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(mark.top, 120 + watermarkInset);
      // A top-left stack starts below the frame the map draws, not below one
      // measured from the window's own corner.
      var zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.top, closeTo(120 + watermarkClearance + 10, 1e-9));
      expect(zoom.left, 10);
      expect(zoom.overlaps(mark), isFalse);

      // A top-right stack stands in the map's corner, below the header.
      child.value = screen(MapControls(map: map));
      await _settle(tester);
      zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.top, 120 + 10);
      expect(zoom.right, 800 - 10);

      // Its panel keeps to the map's safe area too, and the map's edge.
      child.value = screen(
        MapControls(map: map, openPanel: MapPanel.preferences),
      );
      await _settle(tester);
      final panel = tester.getRect(find.byType(PanelSurface));
      expect(panel.top, greaterThanOrEqualTo(120));
      expect(panel.bottom, lessThanOrEqualTo(600 - 34));
      expect(panel.overlaps(mark), isFalse);

      // The view gone, the stack holds its own space again.
      child.value = const MapControls(corner: MapCorner.topLeft);
      await _settle(tester);
      expect(map.shownMap, isNull);
      map.close();
      unawaited(client.close());
    });

    testWidgets('in a right-to-left layout the mark stays at the visual top '
        'left, and the corners are the ones the reader sees', (tester) async {
      reportInsets(tester);
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      Widget screen(MapControls stack) => Stack(
        children: [
          MapView(engine: map),
          stack,
        ],
      );
      final child = ValueNotifier<Widget>(screen(MapControls(map: map)));
      addTearDown(child.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: TapRegionSurface(
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (_) => ValueListenableBuilder<Widget>(
                    valueListenable: child,
                    builder: (_, current, _) => current,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await _settle(tester);

      final mark = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(mark.left, watermarkInset);
      expect(mark.top, 47 + watermarkInset);
      // The default stack stands at the visual top right, clear of the mark.
      var zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.right, 800 - 10);
      expect(zoom.top, 47 + 10);
      expect(zoom.overlaps(mark), isFalse);

      // The top-left corner is the visual top left, below the mark.
      child.value = screen(MapControls(map: map, corner: MapCorner.topLeft));
      await _settle(tester);
      zoom = tester.getRect(find.byType(ZoomControl));
      expect(zoom.left, 10);
      expect(zoom.top, closeTo(47 + watermarkClearance + 10, 1e-9));

      // And the bottom-right corner the visual bottom right.
      child.value = screen(
        MapControls(map: map, corner: MapCorner.bottomRight),
      );
      await _settle(tester);
      final compass = tester.getRect(find.byType(CompassControl));
      expect(compass.right, 800 - 10);
      expect(compass.bottom, 600 - 34 - 10);
      map.close();
      unawaited(client.close());
    });

    testWidgets('where nothing inside the map clears the frame, a panel opens '
        "with its top at the frame's bottom", (tester) async {
      final client = keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      ScriptedMapSurface(map);
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              height: 90,
              child: MapControls(
                map: map,
                zoom: false,
                compass: false,
                openPanel: MapPanel.preferences,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final panel = tester.getRect(find.byType(PanelSurface));
      expect(panel.top, closeTo(watermarkClearance, 1e-9));
      map.close();
      unawaited(client.close());
    });
  });
}

/// An organization a lookup answers holding white label.
final String _whiteLabelOrganization = jsonEncode({
  'data': {
    'awaiting_agreement': false,
    'created_at': '2026-03-14T09:26:53Z',
    'etag': 'organization',
    'id': 'org_1',
    'name': 'Refuges',
    'settings': {
      'default_props': {
        'preferred_language': 'en',
        'preferred_theme': 'light',
        'preferred_unit_length': 'metric',
        'preferred_unit_pace': 'per-time',
        'preferred_unit_slope': 'degrees',
        'preferred_unit_temperature': 'celsius',
        'segments_color': '#bc4a51',
        'terrain': '',
        'terrain_variant': 'light',
        'with_access_restrictions': true,
        'with_collection_itineraries': true,
        'with_collection_zones': true,
        'with_directions_control': true,
        'with_download_control': true,
        'with_navigation_control': true,
        'with_overlays': <Object?>[],
        'with_overlays_control': true,
        'with_preferences_control': true,
        'with_profile_analysis': true,
        'with_profile_characteristics': true,
        'with_profile_elevation': true,
        'with_profile_pace_control': true,
        'with_streetview_control': true,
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
    'white_label': true,
  },
});
