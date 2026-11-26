import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/src/map/contracts/cursor_marker_point.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/geometry_slot.dart';
import 'package:mountaya_elements_flutter/src/map/engines/map_engine.dart';
import 'package:mountaya_elements_flutter/src/map/testing/scripted_map_surface.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/itinerary_waypoint_table.dart';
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
      child: SizedBox(width: 720, child: child),
    ),
  ),
);

void main() {
  testWidgets('a row per place, with a chip per service', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(ItineraryWaypointTable(cache: cache, itineraryId: 'itin')),
    );
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Hut'), findsOneWidget);
    expect(find.text('Summit'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
  });

  testWidgets('an engine the app hands is rendered and stays open as the '
      'table goes', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
    addTearDown(engine.close);
    await tester.pumpWidget(
      _host(ItineraryWaypointTable.engine(engine: engine)),
    );
    await tester.pump();
    expect(find.text('Hut'), findsOneWidget);
    await tester.pumpWidget(_host(const SizedBox()));
    engine.configure(cache, 'other');
    expect(engine.state, isA<ItineraryResourceResolving>());
  });

  testWidgets('a chip filters the rows to the places offering it', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final choices = <List<rest_schema.WaypointAmenity>>[];
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(
          cache: cache,
          itineraryId: 'itin',
          onPickedChanged: choices.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(choices.single, [const rest_schema.WaypointAmenity('food')]);
    expect(find.text('Hut'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Summit'), findsNothing);

    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(choices.last, isEmpty);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('the app holds the choice where it hands one', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(
          cache: cache,
          itineraryId: 'itin',
          picked: const [rest_schema.WaypointAmenity('water')],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Hut'), findsOneWidget);
    expect(find.text('Summit'), findsNothing);
    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(find.text('Summit'), findsNothing);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('a tap pins the marker at the place and hands its id on', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          onWaypointTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hut'));
    await tester.pump();
    expect(tapped, ['hut']);
    final marker = map.state.markers.singleWhere(
      (marker) => marker.id == waypointTableCursorMarkerId,
    );
    expect(marker.position, [6.01, 45.0]);
  });

  testWidgets('onHover takes the map over', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final hovered = <String?>[];
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          onHover: (row) => hovered.add(row?.place.placement.id),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hut'));
    await tester.pump();
    await tester.tap(find.text('Hut'));
    await tester.pump();
    expect(hovered, ['hut', null]);
    expect(map.state.markers, isEmpty);
  });

  testWidgets('a table turned off takes no press on a row or a chip', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final tapped = <String>[];
    final choices = <List<rest_schema.WaypointAmenity>>[];
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(
          cache: cache,
          itineraryId: 'itin',
          enabled: false,
          onWaypointTap: tapped.add,
          onPickedChanged: choices.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hut'), warnIfMissed: false);
    await tester.tap(find.text('Food'), warnIfMissed: false);
    await tester.pump();
    expect(tapped, isEmpty);
    expect(choices, isEmpty);
  });

  testWidgets('a chip is drawn 32 high in a hit area the touch target high', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(ItineraryWaypointTable(cache: cache, itineraryId: 'itin')),
    );
    await tester.pump();
    final chip = find.ancestor(
      of: find.text('Food'),
      matching: find.byType(Semantics),
    );
    expect(tester.getSize(chip.first).height, 48);
    final pill = find.ancestor(
      of: find.text('Food'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(pill.first).height, 32);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a place\'s row pins the marker at its pass and lights no leg', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(
        ItineraryWaypointTable(cache: cache, itineraryId: 'itin', map: map),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hut'));
    await tester.pump();
    expect(
      map.state.markers
          .singleWhere((marker) => marker.id == waypointTableCursorMarkerId)
          .position,
      [6.01, 45.0],
    );
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
    expect(
      map.state.sources.map((source) => source.id),
      isNot(contains(GeometrySlot.emphasis.sourceId)),
    );
  });
}
