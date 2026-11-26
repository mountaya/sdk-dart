import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show debugOnProfilePaint;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/src/map/contracts/cursor_marker_point.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/geometry_slot.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/map_state.dart';
import 'package:mountaya_elements_flutter/src/map/engines/map_engine.dart';
import 'package:mountaya_elements_flutter/src/map/testing/scripted_map_surface.dart';
import 'package:mountaya_elements_flutter/src/renderer/contracts/profile_part.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/itinerary_profile.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/profile_chart.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/profile_distance_axis.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/profile_navigator.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/tap_target.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../conformance/map/map_fixtures.dart';

const String _epoch = '1970-01-01T00:00:00.000Z';

/// An itinerary of two legs climbing east along a parallel, with a place at each end and one
/// where the legs meet.
rest_schema.ItineraryWithDetails _itinerary() => _itineraryOf(
  climb: const [
    [6.0, 45.0, 1000],
    [6.005, 45.0, 1100],
    [6.01, 45.0, 1200],
  ],
  ridge: const [
    [6.01, 45.0, 1200],
    [6.015, 45.0, 1150],
    [6.02, 45.0, 1300],
  ],
);

/// An itinerary of two legs of 240 stretches each rolling east along a parallel, a sample under
/// every column a scrub reads, so each position of a scrub across the chart stands on a sample of
/// its own.
rest_schema.ItineraryWithDetails _rolling() {
  List<List<double>> leg(int from) => [
    for (var index = from; index <= from + 240; index += 1)
      [
        6 + index * 0.0002,
        45.0,
        1200 + (300 * math.sin(index / 24)).roundToDouble(),
      ],
  ];
  return _itineraryOf(climb: leg(0), ridge: leg(240));
}

/// An itinerary of the legs [climb] and [ridge], with a place at each end and one where they
/// meet, each offering services but the last; both legs are the members of the group `traverse`
/// where [grouped].
rest_schema.ItineraryWithDetails _itineraryOf({
  required List<List<double>> climb,
  required List<List<double>> ridge,
  bool grouped = false,
}) {
  Map<String, Object?> segment(
    String id,
    int position,
    List<List<double>> line,
  ) => {
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'geojson': {'type': 'LineString', 'coordinates': line},
    'group_id': grouped ? 'traverse' : null,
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
    'count': {'groups': grouped ? 1 : 0, 'segments': 2, 'waypoints': 3},
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'description': null,
    'distance': null,
    'etag': 'etag',
    'groups': [
      if (grouped)
        {
          'color': '#2b8a3e',
          'created_at': _epoch,
          'created_by': {'id': 'user'},
          'id': 'traverse',
          'itinerary_id': 'itin',
          'name': 'Traverse',
          'revision': 1,
          'speed': null,
        },
    ],
    'has_unpublished_changes': false,
    'id': 'itin',
    'is_private': false,
    'is_verified': false,
    'name': 'Itinerary',
    'organization_id': null,
    'published_at': null,
    'revision': 1,
    'segments': [segment('climb', 0, climb), segment('ridge', 1, ridge)],
    'status': 'draft',
    'updated_at': _epoch,
    'waypoints': [
      waypoint('start', 0, 'Start', climb.first[0], ['water']),
      waypoint('hut', 1, 'Hut', ridge.first[0], ['food', 'water']),
      waypoint('summit', 2, 'Summit', ridge.last[0], []),
    ],
  });
}

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 480, height: 320, child: child)),
  ),
);

/// What a scrub may cost every part the cursor does not move, over the whole scrub: no curve path
/// built, and no rebuild and no repaint of a part placed from the itinerary, the chain or the
/// window alone.
///
/// The curve is the most expensive thing the profile draws and a function of the itinerary and the
/// window alone, so a count above zero is work done per pointer frame for a picture that did not
/// change. The parts are the stat strip where the card states the cursor, the pins and the services
/// over them, the distance scale, the band strip, the section chips and the navigator.
const int profileCursorBudget = 0;

/// What a scrub may cost the profile's root, over the whole scrub: no rebuild.
///
/// The cursor is held in a listenable the dot, the card, the stat strip and the map pin each read,
/// never in the root's state, so the root, which derives everything a scrub does not move, is not
/// built again for each pointer position.
const int scrubRootBudget = 0;

/// How many samples a scrub stands on: a second of scrubbing at a display's frame rate.
const int _positions = 60;

/// An element rebuilt, read as it was: its widget, and the elements it was built under.
typedef _Rebuilt = ({Element element, Widget widget, List<Element> above});

/// A render object painted, read as it was: the render objects it was drawn under.
typedef _Painted = ({RenderObject renderObject, List<RenderObject> above});

/// What frames rebuilt and painted, read through Flutter's debug hooks as each happened, since an
/// element or a render object a later frame lets go of reads nothing afterwards.
typedef _Work = ({List<_Rebuilt> rebuilt, List<_Painted> painted});

/// Runs [frames] with Flutter's rebuild and paint hooks recording into a [_Work], and resets both
/// however [frames] ends.
Future<_Work> _recorded(Future<void> Function() frames) async {
  final work = (rebuilt: <_Rebuilt>[], painted: <_Painted>[]);
  debugOnRebuildDirtyWidget = (element, _) {
    final above = <Element>[];
    element.visitAncestorElements((ancestor) {
      above.add(ancestor);
      return true;
    });
    work.rebuilt.add((element: element, widget: element.widget, above: above));
  };
  debugOnProfilePaint = (renderObject) {
    final above = <RenderObject>[
      for (var at = renderObject.parent; at != null; at = at.parent) at,
    ];
    work.painted.add((renderObject: renderObject, above: above));
  };
  try {
    await frames();
  } finally {
    debugOnRebuildDirtyWidget = null;
    debugOnProfilePaint = null;
  }
  return work;
}

/// The widgets of the profile whose type is named [type], the parts it keeps private among them.
Finder _part(String type) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == type);

/// Whether [painted] is one of [roots] or was drawn under one of them.
bool _paintedUnder(_Painted painted, Set<RenderObject> roots) =>
    roots.contains(painted.renderObject) || painted.above.any(roots.contains);

/// Whether [rebuilt] is one of [roots] or was built under one of them.
bool _builtUnder(_Rebuilt rebuilt, Set<Element> roots) =>
    roots.contains(rebuilt.element) || rebuilt.above.any(roots.contains);

/// Whether [rebuilt] is a widget whose type is named [type].
bool _named(_Rebuilt rebuilt, String type) =>
    rebuilt.widget.runtimeType.toString() == type;

/// A profile of [_rolling]'s itinerary drawing every part it draws on a map, the card at the
/// cursor where [card], mounted and settled, with the map's own states from then on.
Future<({ValueListenable<int?> cursor, List<MapState> states})> _everyPart(
  WidgetTester tester, {
  required bool card,
}) async {
  final cache = ItineraryResourceCache((id, surface) async => _rolling());
  final map = MapEngine(mapClient());
  ScriptedMapSurface(map);
  addTearDown(map.close);
  await tester.pumpWidget(
    _host(
      ItineraryProfile(
        cache: cache,
        itineraryId: 'itin',
        map: map,
        bands: const [
          ProfileClass(from: 0, to: 4000, color: '#e8590c', label: 'Steep'),
        ],
        parts: {
          ProfilePart.amenities,
          ProfilePart.sections,
          ProfilePart.navigator,
          ProfilePart.elevationAxis,
          ProfilePart.distanceAxis,
          if (card) ProfilePart.tooltip,
        },
      ),
    ),
  );
  await tester.pump();
  final states = <MapState>[];
  final listening = map.subscribe().listen(states.add);
  addTearDown(listening.cancel);
  return (
    cursor: tester.widget<ProfileChart>(find.byType(ProfileChart)).cursor,
    states: states,
  );
}

/// A mouse scrubbing across the chart through [_positions] samples, a frame each, with what the
/// frames rebuilt and painted and the samples the cursor stood on.
Future<({_Work work, Set<int?> visited})> _scrub(
  WidgetTester tester,
  ValueListenable<int?> cursor,
) async {
  final chart = tester.getRect(find.byType(ProfileChart));
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: chart.centerLeft + const Offset(1, 0));
  addTearDown(mouse.removePointer);
  await tester.pump();
  final visited = <int?>{};
  final step = (chart.width - 8) / _positions;
  final work = await _recorded(() async {
    for (var position = 0; position < _positions; position += 1) {
      await mouse.moveTo(chart.centerLeft + Offset(4 + position * step, 0));
      await tester.pump();
      visited.add(cursor.value);
    }
  });
  return (work: work, visited: visited);
}

void main() {
  testWidgets('a profile given no height draws its chart 100 logical pixels '
      'high, as both native SDKs do', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            child: SizedBox(
              width: 480,
              child: ItineraryProfile(cache: cache, itineraryId: 'itin'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(ProfileChart)).height, 100);
  });

  testWidgets('states the itinerary and pins its places', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          parts: const {
            ProfilePart.amenities,
            ProfilePart.sections,
            ProfilePart.distanceAxis,
            ProfilePart.navigator,
          },
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ProfileChart), findsOneWidget);
    expect(find.text('Distance'), findsOneWidget);
    expect(find.text('Ascent'), findsOneWidget);
    expect(find.bySemanticsLabel('Hut'), findsOneWidget);
    expect(find.text('climb'), findsOneWidget);
    expect(find.text('ridge'), findsOneWidget);
  });

  testWidgets('a scrub moves the cursor and drives the map beside it', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(ItineraryProfile(cache: cache, itineraryId: 'itin', map: map)),
    );
    await tester.pump();
    final cursor = tester
        .widget<ProfileChart>(find.byType(ProfileChart))
        .cursor;
    final chart = tester.getRect(find.byType(ProfileChart));
    final gesture = await tester.startGesture(
      chart.centerLeft + const Offset(20, 0),
    );
    await tester.pump();
    final first = cursor.value;
    expect(first, isNotNull);
    final marker = map.state.markers.singleWhere(
      (marker) => marker.id == profileCursorMarkerId,
    );
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNotNull);

    await gesture.moveBy(Offset(chart.width / 2, 0));
    await tester.pump();
    expect(cursor.value, greaterThan(first ?? 0));
    final moved = map.state.markers.singleWhere(
      (marker) => marker.id == profileCursorMarkerId,
    );
    expect(moved.position, isNot(marker.position));

    await gesture.up();
    await tester.pump();
    expect(cursor.value, isNull);
    expect(
      map.state.markers.map((marker) => marker.id),
      isNot(contains(profileCursorMarkerId)),
    );
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
  });

  testWidgets('onHover takes the map over, told each sample once', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final hovered = <ElevationPoint?>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          onHover: hovered.add,
        ),
      ),
    );
    await tester.pump();
    final chart = tester.getRect(find.byType(ProfileChart));
    final gesture = await tester.startGesture(
      chart.centerLeft + const Offset(20, 0),
    );
    await tester.pump();
    final first = hovered.single;
    expect(first, isNotNull);
    // A pointer resting on the sample's column tells nothing again.
    await gesture.moveBy(const Offset(0.1, 0));
    await tester.pump();
    expect(hovered, [first]);

    await gesture.moveBy(Offset(chart.width / 2, 0));
    await tester.pump();
    expect(hovered.last?.distance, greaterThan(first?.distance ?? 0));
    await gesture.up();
    await tester.pump();
    expect(hovered.last, isNull);
    expect(map.state.markers, isEmpty);
    expect(map.geometry(GeometrySlot.emphasis).geometry, isNull);
  });

  testWidgets('a scrub writes the map at most once a frame', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    await tester.pumpWidget(
      _host(ItineraryProfile(cache: cache, itineraryId: 'itin', map: map)),
    );
    await tester.pump();
    final cursor = tester
        .widget<ProfileChart>(find.byType(ProfileChart))
        .cursor;
    final stood = <int?>[];
    void stand() => stood.add(cursor.value);
    cursor.addListener(stand);
    addTearDown(() => cursor.removeListener(stand));
    final states = <MapState>[];
    final listening = map.subscribe().listen(states.add);
    addTearDown(listening.cancel);
    final chart = tester.getRect(find.byType(ProfileChart));
    final gesture = await tester.startGesture(
      chart.centerLeft + const Offset(10, 0),
    );
    for (var step = 0; step < 5; step += 1) {
      await gesture.moveBy(const Offset(40, 0));
    }
    expect(stood.whereType<int>().length, greaterThan(1));
    expect(states, isEmpty);
    await tester.pump();
    final positions = {
      for (final state in states)
        for (final marker in state.markers)
          if (marker.id == profileCursorMarkerId) marker.position.join(','),
    };
    expect(positions, hasLength(1));
    await gesture.up();
    await tester.pump();
  });

  testWidgets('a profile turned off lets go and is scrubbed no more', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final hovered = <ElevationPoint?>[];
    Widget profile({required bool enabled}) => _host(
      ItineraryProfile(
        cache: cache,
        itineraryId: 'itin',
        map: map,
        enabled: enabled,
        onHover: hovered.add,
      ),
    );
    await tester.pumpWidget(profile(enabled: true));
    await tester.pump();
    final chart = tester.getRect(find.byType(ProfileChart));
    await tester.startGesture(chart.center);
    await tester.pump();
    expect(hovered.single, isNotNull);

    await tester.pumpWidget(profile(enabled: false));
    await tester.pump();
    expect(hovered, [isNotNull, isNull]);
    final cursor = tester
        .widget<ProfileChart>(find.byType(ProfileChart))
        .cursor;
    expect(cursor.value, isNull);
    final again = await tester.startGesture(chart.center + const Offset(40, 0));
    await tester.pump();
    expect(hovered, hasLength(2));
    await again.up();
  });

  testWidgets('the distance scale and the chips grow with the text scale', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    Future<(double, double)> heights(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 480,
                child: ItineraryProfile(
                  cache: cache,
                  itineraryId: 'itin',
                  parts: const {ProfilePart.distanceAxis, ProfilePart.sections},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return (
        tester.getSize(find.byType(ProfileDistanceAxis)).height,
        tester.getSize(find.bySemanticsLabel('Sections')).height,
      );
    }

    final (axis, chips) = await heights(1);
    expect(axis, 32);
    expect(chips, 36);
    final (largeAxis, largeChips) = await heights(2.5);
    expect(largeAxis, greaterThan(axis));
    expect(largeChips, greaterThan(chips));
    // Every line laid out at that scale fits its row: nothing overflows.
    expect(tester.takeException(), isNull);
  });

  testWidgets('the navigator hands each window on', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final windows = <ProfileRange>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          parts: const {ProfilePart.navigator},
          onWindowChanged: windows.add,
        ),
      ),
    );
    await tester.pump();
    final strip = tester.getRect(find.bySemanticsLabel('Itinerary overview'));
    await tester.dragFrom(
      strip.centerRight - const Offset(2, 0),
      const Offset(-200, 0),
    );
    await tester.pump();
    expect(windows, isNotEmpty);
    expect(windows.last.from, 0);
    expect(windows.last.to, lessThan(windows.first.to + 1));
  });

  testWidgets('a section chip hands its leg on', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          parts: const {ProfilePart.sections},
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('ridge'));
    expect(tapped, ['ridge']);
  });

  // `sdk/SPEC.md` §7, a profile element's own conduct: a chip is pressed where the host listens,
  // hands over the id a row of the segment table answers to, `group:<id>` for a collapsed group,
  // writes nothing to the map, and a disabled profile presses nothing.
  testWidgets('a collapsed group\'s chip hands the group\'s id on', (
    tester,
  ) async {
    final cache = ItineraryResourceCache(
      (id, surface) async => _itineraryOf(
        climb: const [
          [6.0, 45.0, 1000],
          [6.01, 45.0, 1200],
        ],
        ridge: const [
          [6.01, 45.0, 1200],
          [6.02, 45.0, 1300],
        ],
        grouped: true,
      ),
    );
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          parts: const {ProfilePart.sections},
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('climb'), findsNothing);
    await tester.tap(find.text('Traverse'));
    expect(tapped, ['${segmentGroupIdPrefix}traverse']);
  });

  testWidgets('a chip pressed writes nothing to the map', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final map = MapEngine(mapClient());
    ScriptedMapSurface(map);
    addTearDown(map.close);
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          map: map,
          parts: const {ProfilePart.sections},
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    final before = map.state;
    final emphasis = map.geometry(GeometrySlot.emphasis);
    final states = <MapState>[];
    final listening = map.subscribe().listen(states.add);
    addTearDown(listening.cancel);
    await tester.tap(find.text('ridge'));
    await tester.pump();
    expect(tapped, ['ridge']);
    expect(map.state, before);
    expect(map.geometry(GeometrySlot.emphasis), emphasis);
    expect(states, isEmpty);
  });

  testWidgets('a disabled profile presses no chip', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          enabled: false,
          parts: const {ProfilePart.sections},
          onSegmentTap: tapped.add,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('ridge'), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(tapped, isEmpty);
  });

  testWidgets('a chip is no button where nothing listens', (tester) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          parts: const {ProfilePart.sections},
        ),
      ),
    );
    await tester.pump();
    expect(
      find.ancestor(of: find.text('ridge'), matching: find.byType(TapTarget)),
      findsNothing,
    );
    final semantics = tester.getSemantics(find.text('ridge'));
    expect(semantics.flagsCollection.isButton, isFalse);
  });

  testWidgets('a failure is handed on once and draws the empty state', (
    tester,
  ) async {
    final failure = StateError('unreachable');
    final cache = ItineraryResourceCache((id, surface) async => throw failure);
    final errors = <Object>[];
    await tester.pumpWidget(
      _host(
        ItineraryProfile(
          cache: cache,
          itineraryId: 'itin',
          onError: errors.add,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(errors, [failure]);
    expect(
      find.text('This itinerary carries no elevation data.'),
      findsOneWidget,
    );
  });

  testWidgets('an engine the app hands stays open as the profile goes', (
    tester,
  ) async {
    final cache = ItineraryResourceCache((id, surface) async => _itinerary());
    final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
    addTearDown(engine.close);
    await tester.pumpWidget(_host(ItineraryProfile.engine(engine: engine)));
    await tester.pump();
    expect(find.byType(ProfileChart), findsOneWidget);
    await tester.pumpWidget(_host(const SizedBox()));
    engine.configure(cache, 'other');
    expect(engine.state, isA<ItineraryResourceResolving>());
  });

  group('hot-path budgets', () {
    /// The parts a scrub leaves as they were, each placed from the itinerary, the chain or the
    /// window alone, by what names it: the stat strip among them where the card states the
    /// cursor.
    Map<String, Finder> unmoved({required bool card}) => {
      if (card) 'the stat strip': _part('_StatStrip'),
      'the pins': _part('_Pin'),
      'the services': _part('_AmenityStackBadges'),
      'the distance scale': find.byType(ProfileDistanceAxis),
      'the band strip': _part('_StretchStrip'),
      'the section chips': _part('_SectionChips'),
      'the navigator': find.byType(ProfileNavigator),
    };

    /// The positions on the map the cursor's marker was pinned at, in [states], each once.
    Set<String> pinnedAt(List<MapState> states) => {
      for (final state in states)
        for (final marker in state.markers)
          if (marker.id == profileCursorMarkerId) marker.position.join(','),
    };

    for (final card in [true, false]) {
      testWidgets('hot-path budget profile-cursor: sixty samples scrubbed over every '
          'part ${card ? 'and the card' : 'but the card'} build no curve path, '
          'and rebuild and repaint no part the cursor does not move, at most '
          'profileCursorBudget times', (tester) async {
        final (:cursor, :states) = await _everyPart(tester, card: card);
        final layers = find.descendant(
          of: find.byType(ProfileChart),
          matching: find.byType(CustomPaint),
        );
        // The chart's curve and its cursor are the first two of its layers, and the navigator
        // draws the whole curve small.
        final curve = tester.renderObject(layers.at(0));
        final dot = tester.renderObject(layers.at(1));
        final overview = tester.renderObject(
          find
              .descendant(
                of: find.byType(ProfileNavigator),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        // Every part drew before the pointer arrived, so a zero below is a part a scrub left
        // alone and not a part that was never there.
        final parts = unmoved(card: card);
        for (final MapEntry(key: part, value: finder) in parts.entries) {
          expect(finder, findsAtLeastNWidgets(1), reason: part);
        }
        final elements = {
          for (final MapEntry(key: part, value: finder) in parts.entries)
            part: finder.evaluate().toSet(),
        };
        final drawn = {
          for (final MapEntry(key: part, value: built) in elements.entries)
            part: {for (final element in built) ?element.renderObject},
        };

        final (:work, :visited) = await _scrub(tester, cursor);

        // The control: the cursor stood on a sample of its own at every position, and the
        // parts it moves followed it at each: the dot, the card or the strip, and the pin on
        // the map.
        expect(visited, hasLength(_positions));
        expect(
          work.painted.where((painted) => identical(painted.renderObject, dot)),
          hasLength(_positions),
        );
        expect(
          work.rebuilt.where(
            (rebuilt) => _named(rebuilt, card ? '_ReadoutCard' : '_StatStrip'),
          ),
          hasLength(_positions),
        );
        expect(pinnedAt(states), hasLength(_positions));

        expect(
          work.painted
              .where(
                (painted) =>
                    identical(painted.renderObject, curve) ||
                    identical(painted.renderObject, overview),
              )
              .length,
          profileCursorBudget,
          reason: 'curve paths built, the chart\'s and the navigator\'s',
        );
        expect(
          {
            for (final MapEntry(key: part, value: built) in elements.entries)
              part: work.rebuilt
                  .where((rebuilt) => _builtUnder(rebuilt, built))
                  .length,
          },
          {for (final part in parts.keys) part: profileCursorBudget},
          reason: 'rebuilds of the parts a scrub does not move',
        );
        expect(
          {
            for (final MapEntry(key: part, value: roots) in drawn.entries)
              part: work.painted
                  .where((painted) => _paintedUnder(painted, roots))
                  .length,
          },
          {for (final part in parts.keys) part: profileCursorBudget},
          reason: 'paints of the parts a scrub does not move',
        );
      });
    }

    testWidgets('hot-path budget scrub-root: sixty samples scrubbed over every '
        'part rebuild the profile\'s root at most scrubRootBudget times', (
      tester,
    ) async {
      final (:cursor, :states) = await _everyPart(tester, card: false);
      // The root is the profile and every element between it and its chart, which derive
      // everything a scrub does not move.
      final root = <Element>{};
      tester.element(find.byType(ProfileChart)).visitAncestorElements((
        ancestor,
      ) {
        root.add(ancestor);
        return ancestor.widget is! ItineraryProfile;
      });
      expect(
        root.where((element) => element.widget is ItineraryProfile),
        hasLength(1),
      );

      final (:work, :visited) = await _scrub(tester, cursor);

      // The control: the cursor moved at every position and its readers followed it, the
      // strip, the dot and the pin on the map.
      expect(visited, hasLength(_positions));
      expect(
        work.rebuilt.where((rebuilt) => _named(rebuilt, '_StatStrip')),
        hasLength(_positions),
      );
      expect(pinnedAt(states), hasLength(_positions));
      expect(
        work.rebuilt.where((rebuilt) => root.contains(rebuilt.element)).length,
        lessThanOrEqualTo(scrubRootBudget),
        reason: 'rebuilds of the profile\'s root',
      );
    });
  });
}
