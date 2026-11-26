import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_row.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/panel_surface.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;

/// The rows a redraw of the panel may rebuild of those it leaves as they were: none.
///
/// A panel redraws for a zoom note, a sibling's press and its host's own redraw, and a row
/// rebuilt for each lays its label out and paints its glyphs again for a picture that did not
/// change.
const int panelRowsBudget = 0;

/// The redraws a zoom sweep across the overlay's floor may cost the panel: one, as the comparison
/// of the zoom with the floor flips.
///
/// A camera driven frame by frame reports a zoom on every frame and a settle after it, so a
/// panel drawing again on each redraws every row it holds per frame for a note that did not
/// change.
const int zoomThresholdBudget = 1;

/// The word the panel notes the overlay draws nothing yet with, below its floor.
const String _note = 'Zoom in to see points of interest.';

/// A map drawing [_pois] on a scripted surface, its camera at zoom 10.
(MapEngine, ScriptedMapSurface) _poiMap() {
  final client = Mountaya(
    credential: Credential.publishable(key: 'pk_test_abc'),
    httpClient: MockClient((_) async => http.Response('{}', 404)),
  );
  addTearDown(client.close);
  final map = MapEngine(client, geolocation: const InertGeolocation());
  addTearDown(map.close);
  final surface = ScriptedMapSurface(map);
  map
    ..jump(const CameraTarget(zoom: 10))
    ..setSpecification(_pois(), 'pois');
  return (map, surface);
}

/// Draws the frame a change asks for: the state it reports lands, then the frame it schedules.
Future<void> _frame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// Runs [frames] with Flutter's rebuild hook recording the widget of each element rebuilt, read
/// as it is rebuilt, and resets it however [frames] ends.
Future<List<Widget>> _rebuilt(Future<void> Function() frames) async {
  final rebuilt = <Widget>[];
  debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element.widget);
  try {
    await frames();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return rebuilt;
}

/// The label of each panel row among [rebuilt], once per rebuild.
List<String> _rowsAmong(List<Widget> rebuilt) => [
  for (final widget in rebuilt)
    if (widget case PanelRow(:final label)) label,
];

tile_schema.TileSpecification _pois() =>
    tile_schema.TileSpecification.fromJson({
      'sources': [
        {
          'id': 'pois',
          'layers': [
            for (final key in ['poi_food', 'poi_tourism'])
              {
                'id': '$key-icon',
                'key': key,
                'layout': null,
                'paint': null,
                'source_layer': key,
                'type': 'symbol',
                'zoom_max': 22,
                'zoom_min': 0,
              },
          ],
          'tiles': ['https://tiles.test/pois/{z}/{x}/{y}'],
          'type': 'vector',
          'zoom_max': 22,
          'zoom_min': 0,
        },
      ],
    });

void main() {
  testWidgets('a row a drawn concept, a press hides its layers', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    Widget panel({void Function(bool)? onAllToggled}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: PoiPanel(
          map: map,
          labels: const {'poi_food': 'Food'},
          minZoom: 12,
          showsAllToggle: true,
          onAllToggled: onAllToggled,
        ),
      ),
    );
    await tester.pumpWidget(panel());
    expect(find.byType(PoiPanel), findsOneWidget);
    expect(find.text('Food'), findsNothing);

    map.setSpecification(_pois(), 'pois');
    await tester.pump();
    await tester.pump();
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('poi_tourism'), findsOneWidget);
    expect(find.text('Show on the map'), findsOneWidget);
    expect(find.text('Zoom in to see points of interest.'), findsOneWidget);

    await tester.tap(find.text('Food'));
    await tester.pump();
    await tester.pump();
    expect(map.isKeyVisible('poi_food'), isFalse);
    expect(map.isLayerVisible('poi_food-icon'), isFalse);

    bool? all;
    await tester.pumpWidget(panel(onAllToggled: (visible) => all = visible));
    await tester.tap(find.text('Show on the map'));
    expect(all, isFalse);
    map.close();
    unawaited(client.close());
  });

  group('hot-path budgets', () {
    testWidgets('hot-path budget zoom-threshold: a zoom sweep from 10 to 16 in '
        'tenths, a jump and a settle a frame, redraws the POI panel at most '
        'zoomThresholdBudget times', (tester) async {
      final (map, surface) = _poiMap();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: PoiPanel(map: map, minZoom: 12, showsAllToggle: true),
          ),
        ),
      );
      await _frame(tester);
      expect(find.text(_note), findsOneWidget);

      final zooms = <double>[];
      final rebuilt = await _rebuilt(() async {
        for (var tenth = 101; tenth <= 160; tenth += 1) {
          map.jump(CameraTarget(zoom: tenth / 10));
          surface.moveCamera(map.state.camera);
          await _frame(tester);
          zooms.add(map.state.camera.zoom);
        }
      });

      // The control: the camera stood at a zoom of its own each frame, and the note went as the
      // zoom crossed the floor, which only a redraw of the panel takes away.
      expect(zooms.toSet(), hasLength(60));
      expect(find.text(_note), findsNothing);
      expect(
        rebuilt.whereType<PanelSurface>().length,
        lessThanOrEqualTo(zoomThresholdBudget),
        reason: 'redraws of the panel',
      );
    });

    testWidgets('hot-path budget panel-rows: a zoom note, a sibling\'s press '
        'and the host\'s own redraw rebuild at most panelRowsBudget rows of '
        'the POI panel they leave as they were', (tester) async {
      final (map, _) = _poiMap();
      final told = <String>[];
      // The host hands a handler of its own at each of its redraws, as an app writing it inline
      // does.
      Widget host(String generation) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: PoiPanel(
            map: map,
            labels: const {'poi_food': 'Food'},
            minZoom: 12,
            showsAllToggle: true,
            onToggled: (key, visible) {
              told.add('$generation $key $visible');
              map.setKeyVisibility(key, visible: visible);
            },
          ),
        ),
      );
      await tester.pumpWidget(host('first'));
      await _frame(tester);
      expect(find.text(_note), findsOneWidget);

      // The zoom crosses the floor: the note goes, and every row stays as it was.
      final noted = await _rebuilt(() async {
        map.jump(const CameraTarget(zoom: 12.5));
        await _frame(tester);
      });
      expect(find.text(_note), findsNothing);

      // A press hides one row's concept: that row changes, and its siblings and the row over
      // them all, still on, stay as they were.
      final pressed = await _rebuilt(() async {
        await tester.tap(find.text('Food'));
        await _frame(tester);
      });
      expect(map.isKeyVisible('poi_food'), isFalse);

      // The host draws again with a handler of its own, and a press reaches that one.
      final redrawn = await _rebuilt(() async {
        await tester.pumpWidget(host('second'));
        await _frame(tester);
      });
      await tester.tap(find.text('poi_tourism'));
      await _frame(tester);

      // The control: the press reached the handler of the host's redraw it was made under, the
      // panel drew again for each of the three, and the row the press changed was redrawn.
      expect(told, ['first poi_food false', 'second poi_tourism false']);
      for (final rebuilt in [noted, pressed, redrawn]) {
        expect(rebuilt.whereType<PanelSurface>(), hasLength(1));
      }
      expect(_rowsAmong(pressed), ['Food']);
      expect(
        [
          ..._rowsAmong(noted),
          ..._rowsAmong(pressed).where((label) => label != 'Food'),
          ..._rowsAmong(redrawn),
        ],
        hasLength(panelRowsBudget),
        reason: 'rows rebuilt by a redraw that left them as they were',
      );
    });
  });
}
