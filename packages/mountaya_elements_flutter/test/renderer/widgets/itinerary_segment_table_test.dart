import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart'
    show GeoJsonLineString, GeoJsonPoint;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart'
    show MapLayer, MapSource, QueriedFeature;
import 'package:mountaya_elements_flutter/src/map/contracts/cursor_marker_point.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/geometry_slot.dart';
import 'package:mountaya_elements_flutter/src/map/engines/map_engine.dart';
import 'package:mountaya_elements_flutter/src/map/testing/scripted_map_surface.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/itinerary_segment_table.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/itinerary_sparkline.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/pointed_row.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../conformance/map/map_fixtures.dart';

const String _epoch = '1970-01-01T00:00:00.000Z';

/// An itinerary of two legs climbing east along a parallel, with a place at each end and one
/// where the legs meet.
rest_schema.ItineraryWithDetails _itinerary() {
  Map<String, Object?> segment(
    String id,
    int position,
    List<List<double>> line,
  ) => {
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'geojson': {'type': 'LineString', 'coordinates': line},
    'id': id,
    'itinerary_id': 'itin',
    'mode': 'linestring',
    'name': id,
    'position': position,
    'revision': 1,
  };
  Map<String, Object?> waypoint(
    String id,
    int position,
    String name,
    double lng,
    List<String> amenities,
  ) => {
    'amenities': amenities,
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'geojson': {
      'type': 'Point',
      'coordinates': [lng, 45.0],
    },
    'id': id,
    'itinerary_id': 'itin',
    'mode': 'point',
    'name': name,
    'position': position,
    'revision': 1,
  };
  return rest_schema.ItineraryWithDetails.fromJson({
    'activity_id': 'hiking',
    'ascent': null,
    'count': {'groups': 0, 'segments': 2, 'waypoints': 3},
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'description': null,
    'distance': null,
    'etag': 'etag',
    'groups': const <Object?>[],
    'has_unpublished_changes': false,
    'id': 'itin',
    'is_private': false,
    'is_verified': false,
    'name': 'Itinerary',
    'organization_id': null,
    'published_at': null,
    'revision': 1,
    'segments': [
      segment('climb', 0, [
        [6.0, 45.0, 1000],
        [6.005, 45.0, 1100],
        [6.01, 45.0, 1200],
      ]),
      segment('ridge', 1, [
        [6.01, 45.0, 1200],
        [6.015, 45.0, 1150],
        [6.02, 45.0, 1300],
      ]),
    ],
    'status': 'draft',
    'updated_at': _epoch,
    'waypoints': [
      waypoint('start', 0, 'Start', 6.0, ['water']),
      waypoint('hut', 1, 'Hut', 6.01, ['food', 'water']),
      waypoint('summit', 2, 'Summit', 6.02, []),
    ],
  });
}

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 640, child: child),
    ),
  ),
);

void main() {
  testWidgets('a row per leg, each cell from its column', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(ItinerarySegmentTable(cache: cache, itineraryId: 'itin')),
    );
    expect(find.text('Reading the itinerary…'), findsOneWidget);
    await tester.pump();
    expect(find.text('Segment'), findsOneWidget);
    expect(find.text('climb'), findsOneWidget);
    expect(find.text('ridge'), findsOneWidget);
    expect(find.byType(ItinerarySparkline), findsNWidgets(2));
  });

  testWidgets('an engine the app hands is rendered and stays open as the '
      'table goes', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
    addTearDown(engine.close);
    await tester.pumpWidget(
      _host(ItinerarySegmentTable.engine(engine: engine)),
    );
    await tester.pump();
    expect(find.text('climb'), findsOneWidget);
    await tester.pumpWidget(_host(const SizedBox()));
    engine.configure(cache, 'other');
    expect(engine.state, isA<ItineraryResourceResolving>());
  });

  testWidgets('a tap lights the leg on the map and a second lets it go', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItinerarySegmentTable(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          emphasisColor: '#ff0000',
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('ridge'));
    await tester.pump();
    expect(tapped, ['ridge']);
    final lit = map.geometry(GeometrySlot.emphasis);
    expect(lit.geometry, isA<GeoJsonLineString>());
    expect(lit.color, '#ff0000');
    expect(
      map.state.markers.map((marker) => marker.id),
      contains(segmentTableCursorMarkerId),
    );

    await tester.tap(find.text('ridge'));
    await tester.pump();
    expect(tapped, ['ridge', 'ridge']);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
    expect(
      map.state.markers.map((marker) => marker.id),
      isNot(contains(segmentTableCursorMarkerId)),
    );
  });

  testWidgets('the table takes down what it lit as it goes', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(ItinerarySegmentTable(cache: cache, itineraryId: 'itin', map: map)),
    );
    await tester.pump();
    await tester.tap(find.text('climb'));
    await tester.pump();
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNotNull);
    await tester.pumpWidget(_host(const SizedBox()));
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
    expect(map.state.markers, isEmpty);
  });

  testWidgets('strings name the words the table reads', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(
        ItinerarySegmentTable(
          cache: cache,
          itineraryId: 'itin',
          strings: const {'table.segment': 'Leg'},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Leg'), findsOneWidget);
  });

  testWidgets('onHover takes the map over, told what is pointed at once', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final hovered = <String?>[];
    await tester.pumpWidget(
      _host(
        ItinerarySegmentTable(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          onHover: (row) => hovered.add(row?.id),
        ),
      ),
    );
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('climb')));
    await tester.pump();
    await mouse.moveTo(
      tester.getCenter(find.text('climb')) + const Offset(4, 0),
    );
    await tester.pump();
    await tester.tap(find.text('ridge'));
    await tester.pump();
    await tester.tap(find.text('ridge'));
    await tester.pump();
    expect(hovered, ['climb', 'ridge', null]);
    expect(map.state.markers, isEmpty);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
  });

  testWidgets('a table that goes while a row is pointed at goes quietly, and '
      'takes down what it lit', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(ItinerarySegmentTable(cache: cache, itineraryId: 'itin', map: map)),
    );
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(790, 590));
    await mouse.moveTo(tester.getCenter(find.text('climb')));
    await tester.pump();
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNotNull);

    await tester.pumpWidget(_host(const SizedBox()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
  });

  testWidgets('a pointer moving between rows draws those two again alone', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(ItinerarySegmentTable(cache: cache, itineraryId: 'itin')),
    );
    await tester.pump();
    final rebuilt = <String>[];
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget case PointedRow(:final rowKey)) rebuilt.add(rowKey);
      if (element.widget is ItinerarySparkline) rebuilt.add('sparkline');
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('climb')));
    await tester.pump();
    expect(rebuilt, hasLength(1));
    rebuilt.clear();
    await mouse.moveTo(tester.getCenter(find.text('ridge')));
    await tester.pump();
    expect(rebuilt, hasLength(2));
    expect(rebuilt, isNot(contains('sparkline')));
  });

  testWidgets('a table turned off lets go and takes no press', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final tapped = <String>[];
    Widget table({required bool enabled}) => _host(
      ItinerarySegmentTable(
        cache: cache,
        itineraryId: 'itin',
        map: map,
        enabled: enabled,
        onSegmentTap: tapped.add,
      ),
    );
    await tester.pumpWidget(table(enabled: true));
    await tester.pump();
    await tester.tap(find.text('ridge'));
    await tester.pump();
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNotNull);

    await tester.pumpWidget(table(enabled: false));
    await tester.pump();
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
    expect(map.state.markers, isEmpty);
    await tester.tap(find.text('climb'), warnIfMissed: false);
    await tester.pump();
    expect(tapped, ['ridge']);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
  });

  testWidgets('a row pins the marker at the sample nearest its leg\'s end, and '
      'the row the app names is lit in place of the one a hover on the map '
      'would light', (tester) async {
    final semantics = tester.ensureSemantics();
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    final surface = ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(
        ItinerarySegmentTable(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          highlighted: 'ridge',
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getSemantics(find.text('ridge')),
      isSemantics(isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('climb')),
      isSemantics(isSelected: false),
    );

    // A leg lit and hovered on the map lights no row while the app names one.
    map
      ..setGeometry(
        const GeoJsonLineString([
          [6.0, 45.0],
          [6.01, 45.0],
        ]),
        GeometrySlot.emphasis,
      )
      ..addSource(
        MapSource.geoJson(id: 'itin', data: GeoJsonFeatureCollection(const [])),
      )
      ..addLayer(
        MapLayer(
          id: 'itin-line',
          type: tile_schema.TileLayerType.line,
          source: 'itin',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    surface
      ..rendered = [
        QueriedFeature(
          properties: const {'segment_id': 'climb'},
          geometry: const GeoJsonPoint([6.005, 45.0]),
          layer: 'itin-line',
        ),
      ]
      ..hover([10, 10], [6.005, 45.0])
      ..drawFrame();
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.text('climb')),
      isSemantics(isSelected: false),
    );
    expect(
      tester.getSemantics(find.text('ridge')),
      isSemantics(isSelected: true),
    );

    await tester.tap(find.text('climb'));
    await tester.pump();
    final marker = map.state.markers.singleWhere(
      (marker) => marker.id == segmentTableCursorMarkerId,
    );
    expect(marker.position, [6.01, 45.0]);
    semantics.dispose();
  });

  testWidgets('a leg hovered on the map lights its row and pins nothing, and '
      'a pointer leaving the map lets it go', (tester) async {
    final semantics = tester.ensureSemantics();
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    final surface = ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(ItinerarySegmentTable(cache: cache, itineraryId: 'itin', map: map)),
    );
    await tester.pump();
    map
      ..addSource(
        MapSource.geoJson(id: 'itin', data: GeoJsonFeatureCollection(const [])),
      )
      ..addLayer(
        MapLayer(
          id: 'itin-line',
          type: tile_schema.TileLayerType.line,
          source: 'itin',
          rank: LayerRank.itineraryLine.rank,
        ),
      );
    surface
      ..rendered = [
        QueriedFeature(
          properties: const {'segment_id': 'ridge'},
          geometry: const GeoJsonPoint([6.015, 45.0]),
          layer: 'itin-line',
        ),
      ]
      ..hover([10, 10], [6.015, 45.0])
      ..drawFrame();
    // The map tells the hover on its next turn, and the row is drawn lit on
    // the frame after.
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.text('ridge')),
      isSemantics(isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('climb')),
      isSemantics(isSelected: false),
    );
    expect(map.state.markers, isEmpty);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);

    surface.leave([10, 10], [6.015, 45.0]);
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.text('ridge')),
      isSemantics(isSelected: false),
    );
    semantics.dispose();
  });
}
