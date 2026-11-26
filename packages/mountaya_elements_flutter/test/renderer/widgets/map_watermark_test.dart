import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/map_readout_card.dart';
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        ElementLayout,
        OrganizationRead,
        watermarkClearance,
        watermarkHeight,
        watermarkInset;

Widget _host(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

/// The window's insets on a phone drawing its map full bleed: the status
/// bar and a notch above, a cutout on the left in landscape, and the home
/// indicator below.
const EdgeInsets _insets = EdgeInsets.fromLTRB(30, 47, 0, 34);

/// Has the window 800 by 600 logical pixels report [insets] as the
/// operating system reports its bars and cutout, through the view's own
/// `viewPadding`, with no keyboard standing, so its `padding` is the same.
void _reportInsets(WidgetTester tester, EdgeInsets insets) {
  final bars = FakeViewPadding(
    left: insets.left,
    top: insets.top,
    right: insets.right,
    bottom: insets.bottom,
  );
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1
    ..viewPadding = bars
    ..viewInsets = FakeViewPadding.zero
    ..padding = bars;
  addTearDown(tester.view.reset);
}

/// Has the on-screen keyboard stand [height] high over the window's bottom,
/// the view's `viewInsets`, its `padding` derived as `dart:ui` derives it on
/// a device, each side the bars' `viewPadding` less the keyboard's inset and
/// never below none, so a bar the keyboard covers reads there as no inset.
void _raiseKeyboard(WidgetTester tester, double height) {
  final bars = tester.view.viewPadding;
  tester.view
    ..viewInsets = FakeViewPadding(bottom: height)
    ..padding = FakeViewPadding(
      left: bars.left,
      top: bars.top,
      right: bars.right,
      bottom: math.max(0, bars.bottom - height),
    );
}

/// Where what [finder] finds is cut, in the window: every clip met between it
/// and the map's view, or `null` where nothing between them cuts it.
Rect? _cutOf(WidgetTester tester, Finder finder) {
  final view = tester.renderObject(find.byType(MapView));
  var node = tester.renderObject(finder);
  Rect? cut;
  while (node != view) {
    final parent = node.parent;
    if (parent == null) break;
    if (parent.describeApproximatePaintClip(node) case final clip?) {
      final inWindow = MatrixUtils.transformRect(
        parent.getTransformTo(null),
        clip,
      );
      cut = cut?.intersect(inWindow) ?? inWindow;
    }
    node = parent;
  }
  return cut;
}

/// A client holding no publishable key, so its map draws the mark at once.
Mountaya _keyless() => Mountaya(
  credential: Credential.share(token: 'share_abc'),
  httpClient: MockClient((_) async => http.Response('{}', 404)),
);

/// The organization a lookup answers, holding [whiteLabel], its embed
/// defaults turning off every control a map shows by default.
String _organization({required bool whiteLabel}) => jsonEncode({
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
        'with_directions_control': false,
        'with_download_control': false,
        'with_navigation_control': false,
        'with_overlays': <Object?>[],
        'with_overlays_control': false,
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
    'white_label': whiteLabel,
  },
});

/// A client holding the key [key] on an origin of its own, its lookup answered
/// [whiteLabel], every other request a 404.
Mountaya _client(String key, {required bool whiteLabel}) => Mountaya(
  credential: Credential.publishable(key: key),
  baseUrls: BaseUrls(rest: Uri.parse('https://api-$key.test')),
  httpClient: MockClient((request) async {
    if (request.url.path == '/v1/organizations/lookup') {
      return http.Response(
        _organization(whiteLabel: whiteLabel),
        200,
        headers: const {'content-type': 'application/json'},
      );
    }
    return http.Response('{}', 404);
  }),
);

void main() {
  testWidgets('a client holding no publishable key draws the mark at once', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await tester.pumpWidget(_host(MapView(engine: map)));
    await tester.pump();

    expect(find.bySemanticsLabel('Visit Mountaya'), findsOneWidget);
    expect(map.state.organizationRead, OrganizationRead.noKey);
    final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
    expect(frame.left, -4);
    expect(frame.width, 180);
    map.close();
    unawaited(client.close());
  });

  testWidgets('the mark waits on the read, and white label keeps it off', (
    tester,
  ) async {
    final client = _client('pk_test_white', whiteLabel: true);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await tester.pumpWidget(_host(MapView(engine: map)));
    expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);
    await tester.runAsync(() => map.loadOrganization());
    await tester.pump();

    expect(map.organization?.white_label, isTrue);
    expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);
    map.close();
    unawaited(client.close());
  });

  testWidgets('an organization without white label draws the mark, and the '
      'controls keep their fixed defaults whatever it sets', (tester) async {
    final client = _client('pk_test_marked', whiteLabel: false);
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await tester.pumpWidget(
      _host(
        Stack(
          children: [
            MapView(engine: map),
            Overlay(
              initialEntries: [
                OverlayEntry(builder: (_) => MapControls(map: map)),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.runAsync(() => map.loadOrganization());
    await tester.pump();

    expect(find.bySemanticsLabel('Visit Mountaya'), findsOneWidget);
    // The organization's answer serves the watermark alone: no flag is read
    // from it.
    expect(find.byType(ZoomControl), findsOneWidget);
    expect(find.byType(CompassControl), findsOneWidget);
    expect(find.bySemanticsLabel('Preferences'), findsOneWidget);
    map.close();
    unawaited(client.close());
  });

  testWidgets('a long press opens the readout and a tap closes it', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.share(token: 'share_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await tester.pumpWidget(_host(MapView(engine: map)));
    map.longTapped([120, 80], [6.8652, 45.9237]);
    await tester.pump();

    await tester.pump();
    expect(map.state.readout?.position, [6.8652, 45.9237]);
    expect(find.text('45.9237°N 6.8652°E'), findsOneWidget);
    expect(find.text('Copy coordinates'), findsOneWidget);
    expect(find.text('Zoom in to see more details.'), findsOneWidget);
    map.tapped([10, 10], [6.8, 45.9]);
    await tester.pump();
    await tester.pump();
    expect(find.text('45.9237°N 6.8652°E'), findsNothing);

    await tester.pumpWidget(_host(MapView(engine: map, readout: false)));
    map.longTapped([120, 80], [6.8652, 45.9237]);
    await tester.pump();
    expect(map.state.readout, isNull);
    map.close();
    unawaited(client.close());
  });

  group('the safe area', () {
    testWidgets('a map drawn full bleed shows the mark below the insets', (
      tester,
    ) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      await tester.pump();

      final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.left, 30 + ElementLayout.watermarkInset);
      expect(frame.top, 47 + ElementLayout.watermarkInset);
      expect(frame.height, closeTo(watermarkHeight, 1e-9));
      map.close();
      unawaited(client.close());
    });

    testWidgets("the insets are the view's own, which no MediaQuery above the "
        'map rewrites', (tester) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => MediaQuery.removePadding(
              context: context,
              removeLeft: true,
              removeTop: true,
              child: MapView(engine: map),
            ),
          ),
        ),
      );
      await tester.pump();

      final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.topLeft, const Offset(26, 43));
      map.close();
      unawaited(client.close());
    });

    testWidgets('a map below the insets, or in a SafeArea, starts at its '
        'own corner', (tester) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(
        _host(
          Stack(
            children: [
              Positioned(
                left: 40,
                top: 100,
                width: 400,
                height: 300,
                child: MapView(engine: map),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      var frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.topLeft, const Offset(36, 96));

      await tester.pumpWidget(_host(SafeArea(child: MapView(engine: map))));
      await tester.pump();
      frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.topLeft, const Offset(26, 43));
      map.close();
      unawaited(client.close());
    });

    testWidgets('the on-screen keyboard neither adds to the safe area nor '
        'shrinks it, so it moves nothing the map lays over its canvas', (
      tester,
    ) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      await tester.pump();

      Future<Rect> openAt(double x, double y) async {
        map.longTapped([x, y], [6.8652, 45.9237]);
        await tester.pump();
        await tester.pump();
        return tester.getRect(find.byType(MapReadoutCard));
      }

      final mark = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      final credits = tester.getRect(find.bySemanticsLabel('© Mountaya'));
      expect(credits.bottom, lessThanOrEqualTo(600 - 34));
      final unhidden = await openAt(300, 380);
      expect(unhidden.topLeft, const Offset(300, 380));
      // A point whose card would reach past the home indicator and not past
      // the window's bottom: the bars' inset alone flips it above the point.
      final low = 600 - 34 - unhidden.height + 10;
      final flipped = await openAt(300, low);
      expect(flipped.bottom, low);

      // A keyboard over the window's lower half, covering the home
      // indicator, so the view's padding reads no inset at the bottom while
      // it stands, as `dart:ui` derives it on a device.
      _raiseKeyboard(tester, 300);
      await tester.pump();
      await tester.pump();
      expect(tester.view.padding.bottom, 0);
      expect(tester.view.viewPadding.bottom, 34);

      // The card still stands at a point under the keyboard, is still
      // flipped by the home indicator it covers, and the mark and the
      // credits stand where they stood.
      expect(await openAt(300, 380), unhidden);
      expect(await openAt(300, low), flipped);
      expect(tester.getRect(find.bySemanticsLabel('Visit Mountaya')), mark);
      expect(tester.getRect(find.bySemanticsLabel('© Mountaya')), credits);

      // Nor does the keyboard going move anything back.
      _raiseKeyboard(tester, 0);
      await tester.pump();
      await tester.pump();
      expect(await openAt(300, low), flipped);
      expect(tester.getRect(find.bySemanticsLabel('© Mountaya')), credits);
      map.close();
      unawaited(client.close());
    });

    testWidgets('the readout stands at the point, flipped to stay inside the '
        'safe area', (tester) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      await tester.pump();

      Rect card() => tester.getRect(find.byType(MapReadoutCard));

      // Its top-left corner at the point.
      map.longTapped([300, 200], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      expect(card().topLeft, const Offset(300, 200));
      expect(card().width, ElementLayout.readoutWidth);

      // Flipped left of a point by the right edge.
      map.longTapped([700, 200], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      expect(card().right, 700);

      // Flipped above a point by the bottom edge, clear of the home
      // indicator.
      map.longTapped([400, 560], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      expect(card().bottom, lessThanOrEqualTo(600 - 34));
      expect(card().bottom, lessThanOrEqualTo(560));
      map.close();
      unawaited(client.close());
    });

    testWidgets('the readout moves clear of the frame by the smallest move', (
      tester,
    ) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      await tester.pump();
      final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));

      // A press under the mark opens the card below the frame, at the
      // point's left.
      map.longTapped([60, 70], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      final card = tester.getRect(find.byType(MapReadoutCard));
      expect(card.overlaps(frame), isFalse);
      expect(card.left, 60);
      expect(card.top, closeTo(frame.bottom, 1e-9));
      map.close();
      unawaited(client.close());
    });

    testWidgets(
      "a tapped marker's label keeps to the safe area and moves clear "
      'of the frame by the smallest move, never over the mark',
      (tester) async {
        _reportInsets(tester, _insets);
        final client = _keyless();
        final map = MapEngine(client, geolocation: const InertGeolocation())
          ..addMarker(
            const MapMarker(id: 'under', position: [60, 70], label: 'Refuge'),
          )
          ..addMarker(
            const MapMarker(id: 'edge', position: [170, 80], label: 'Source'),
          )
          ..addMarker(
            const MapMarker(id: 'bar', position: [100, 20], label: 'Col'),
          );
        // A map 200 wide at the window's top-left corner, drawn full bleed.
        await tester.pumpWidget(
          _host(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                height: 600,
                child: MapView(engine: map),
              ),
            ),
          ),
        );
        await tester.pump();
        final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
        // The view's scripted surface projects a position as its point.
        final surface = ScriptedMapSurface(map);
        Rect label(String text) => tester.getRect(
          find
              .ancestor(
                of: find.text(text),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );

        // Beside its pin it would cover the mark: it stands below the frame,
        // the shorter move, still past its pin.
        surface.tap([60, 70], [60, 70]);
        await tester.pump();
        await tester.pump();
        expect(label('Refuge').overlaps(frame), isFalse);
        expect(label('Refuge').top, closeTo(frame.bottom, 1e-9));
        expect(label('Refuge').left, 60 + 18);

        // By the map's right edge, it is moved back inside the safe area, then
        // clear of the frame.
        surface.tap([170, 80], [170, 80]);
        await tester.pump();
        await tester.pump();
        expect(label('Source').right, lessThanOrEqualTo(200));
        expect(label('Source').overlaps(frame), isFalse);

        // Under the status bar, it keeps below it, and below the frame.
        surface.tap([100, 20], [100, 20]);
        await tester.pump();
        await tester.pump();
        expect(label('Col').top, greaterThanOrEqualTo(47));
        expect(label('Col').overlaps(frame), isFalse);
        map.close();
        unawaited(client.close());
      },
    );

    testWidgets('the safe area is read again as a scroll view moves the map, '
        'with no layout of its own', (tester) async {
      _reportInsets(tester, _insets);
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                const SizedBox(height: 200),
                SizedBox(height: 400, child: MapView(engine: map)),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      var frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.top, 200 + watermarkInset);
      expect(frame.left, 30 + watermarkInset);

      // Scrolled 180 up, the map's top stands under the status bar: the mark
      // moves below it as the frame after the scroll is drawn.
      scroll.jumpTo(180);
      await tester.pump();
      await tester.pump();
      frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));
      expect(frame.top, 47 + watermarkInset);
      map.close();
      unawaited(client.close());
    });

    testWidgets("the readout writes in the device's time zone the view read, "
        'in none before the read answers, and in none, never UTC, where the '
        'device names none', (tester) async {
      const channel =
          'dev.flutter.pigeon.mountaya_elements_flutter.TimeZoneHostApi.readTimeZone';
      const codec = StandardMessageCodec();
      final answers = <Completer<ByteData?>>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMessageHandler(channel, (_) {
        final answer = Completer<ByteData?>();
        answers.add(answer);
        return answer.future;
      });
      addTearDown(() => messenger.setMockMessageHandler(channel, null));
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      map.longTapped([300, 200], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      MapReadoutCard card() =>
          tester.widget<MapReadoutCard>(find.byType(MapReadoutCard));
      expect(card().timeZone, isNull);

      for (final answer in answers) {
        answer.complete(codec.encodeMessage(['Asia/Tokyo']));
      }
      await tester.pump();
      await tester.pump();
      expect(card().timeZone, 'Asia/Tokyo');

      // Each readout reads the zone afresh, and a device that names none
      // hands the card none.
      map.longTapped([320, 220], [6.8653, 45.9238]);
      await tester.pump();
      await tester.pump();
      for (final answer in answers) {
        if (!answer.isCompleted) answer.complete(codec.encodeMessage([null]));
      }
      await tester.pump();
      await tester.pump();
      expect(card().timeZone, isNull);
      map.close();
      unawaited(client.close());
    });

    testWidgets('where nothing inside the map clears the frame, the readout '
        "opens with its top at the frame's bottom", (tester) async {
      final client = _keyless();
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              height: 120,
              child: MapView(engine: map),
            ),
          ),
        ),
      );
      await tester.pump();
      final frame = tester.getRect(find.bySemanticsLabel('Visit Mountaya'));

      map.longTapped([40, 30], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      final card = tester.getRect(find.byType(MapReadoutCard));
      expect(card.top, closeTo(frame.bottom, 1e-9));
      expect(card.overlaps(frame), isFalse);
      // The map's edge cuts what of the card cannot stand inside it.
      expect(card.bottom, greaterThan(120));
      expect(
        _cutOf(tester, find.byType(MapReadoutCard)),
        const Rect.fromLTWH(0, 0, 300, 120),
      );
      map.close();
      unawaited(client.close());
    });

    testWidgets('the frame is held while the read waits, and released once it '
        'answers white label', (tester) async {
      final lookups = <Completer<http.Response>>[];
      final client = Mountaya(
        credential: Credential.publishable(key: 'pk_test_held'),
        baseUrls: BaseUrls(rest: Uri.parse('https://api-held.test')),
        httpClient: MockClient((request) {
          final lookup = Completer<http.Response>();
          lookups.add(lookup);
          return lookup.future;
        }),
      );
      final map = MapEngine(client, geolocation: const InertGeolocation());
      await tester.pumpWidget(_host(MapView(engine: map)));
      await tester.pump();
      expect(map.state.organizationRead, OrganizationRead.waiting);
      expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);

      Rect card() => tester.getRect(find.byType(MapReadoutCard));

      // No mark is drawn yet, and the card keeps clear of where it lands.
      map.longTapped([60, 30], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      expect(card().top, closeTo(watermarkClearance, 1e-9));

      lookups.single.complete(
        http.Response(
          _organization(whiteLabel: true),
          200,
          headers: const {'content-type': 'application/json'},
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(map.state.organizationRead, OrganizationRead.answered);
      map.longTapped([60, 30], [6.8652, 45.9237]);
      await tester.pump();
      await tester.pump();
      expect(card().topLeft, const Offset(60, 30));
      map.close();
      unawaited(client.close());
    });
  });

  testWidgets('the mark is drawn once one attempt has waited its budget, and '
      'a later answer of white label takes it away', (tester) async {
    final lookups = <Completer<http.Response>>[];
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_slow'),
      baseUrls: BaseUrls(rest: Uri.parse('https://api-slow.test')),
      httpClient: MockClient((request) {
        final lookup = Completer<http.Response>();
        lookups.add(lookup);
        return lookup.future;
      }),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    await tester.pumpWidget(_host(MapView(engine: map)));
    await tester.pump(const Duration(seconds: 34));
    expect(map.state.organizationRead, OrganizationRead.waiting);
    expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);

    // One attempt's budget, 35 seconds, passes with no answer: the mark is
    // drawn while the read goes on.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(map.state.organizationRead, OrganizationRead.timedOut);
    expect(find.bySemanticsLabel('Visit Mountaya'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(lookups, hasLength(2));
    lookups[1].complete(
      http.Response(
        _organization(whiteLabel: true),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(map.state.organizationRead, OrganizationRead.answered);
    expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);
    map.close();
    unawaited(client.close());
  });

  testWidgets('a view handed another engine reads its organization', (
    tester,
  ) async {
    final first = _client('pk_test_first', whiteLabel: true);
    final second = _client('pk_test_second', whiteLabel: false);
    final one = MapEngine(first, geolocation: const InertGeolocation());
    final other = MapEngine(second, geolocation: const InertGeolocation());
    await tester.pumpWidget(_host(MapView(engine: one)));
    await tester.runAsync(() => one.loadOrganization());
    await tester.pump();
    expect(find.bySemanticsLabel('Visit Mountaya'), findsNothing);

    // The same view, at the same place in the tree, handed another engine.
    await tester.pumpWidget(_host(MapView(engine: other)));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();
    expect(other.organization?.white_label, isFalse);
    expect(find.bySemanticsLabel('Visit Mountaya'), findsOneWidget);
    one.close();
    other.close();
    unawaited(first.close());
    unawaited(second.close());
  });
}
