/// Trail's journey, the contract's sdk/trail.yaml `journey`: no setting, the demo itinerary, the
/// replay at `replayMetersPerSecond`, the arrival within `arrivalSeconds` of the press on Start,
/// and the waypoint instructions the demo's route yields, `waypoints`.
library;

import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart'
    show SearchControl;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_trail/words.dart';
import 'package:mountaya_trail/trail_app.dart';
import 'package:mountaya_trail/trail_itineraries.dart';
import 'package:mountaya_trail/trail_settings.dart';

/// The speed of the replay in the journey, its `replayMetersPerSecond`.
const double _replayMetersPerSecond = 100;

/// The bound the journey's arrival falls within after the press on Start, its `arrivalSeconds`.
const Duration _arrivalWithin = Duration(seconds: 30);

/// The waypoint instructions the demo's route yields in the journey, its `waypoints`.
const List<String> _waypoints = ['Les Nants', 'Clairière des Nants'];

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

/// The element the journey finds by [identifier], an id of trail.yaml's `accessibility`.
Finder _marked(String identifier) => find.bySemanticsIdentifier(identifier);

/// The instruction shown, `trail.instruction`'s text, or `null` where none is.
String? _instruction(WidgetTester tester) {
  final text = find.descendant(
    of: _marked('trail.instruction'),
    matching: find.byType(Text),
  );
  return text.evaluate().isEmpty ? null : tester.widget<Text>(text.first).data;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the journey: with no setting the notice stands, the profile '
      'draws the demo, and Replay at 100 m/s says a waypoint and arrives '
      'within 30 s of Start, which Stop shows again', (tester) async {
    // The journey finds each element by its accessibility identifier, which semantics carry.
    final semantics = tester.ensureSemantics();
    try {
      await _walk(tester);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('the map is drawn full bleed, and neither the search box nor '
      "the sheet, dragged as far up as it goes, lays over the watermark's "
      'frame', (tester) async {
    // The mark is found by the word assistive technologies read it as, which semantics carry. The
    // handle is disposed in the test itself: the binding checks that none is left as the test
    // ends, before any tear-down runs.
    final semantics = tester.ensureSemantics();
    try {
      await _fullBleed(tester);
    } finally {
      semantics.dispose();
    }
  });
}

/// The full-bleed checks: the mark at the safe area's top, and neither the search box nor the
/// sheet, dragged as far up as it goes, over its frame.
Future<void> _fullBleed(WidgetTester tester) async {
  // A key no organization holds: the read of the organization fails, so the map draws the mark.
  await tester.pumpWidget(
    const TrailApp(settings: TrailSettings(publishableKey: 'pk_test_trail')),
  );
  final mark = find.bySemanticsLabel(
    ElementsScope.standard.word('watermark.label'),
  );
  await _pumpUntil(tester, () => mark.evaluate().isNotEmpty, turns: 450);
  expect(mark, findsOneWidget);
  final frame = tester.getRect(mark);
  final padding = MediaQuery.paddingOf(tester.element(mark));
  expect(frame.top, greaterThanOrEqualTo(padding.top - 4));
  final search = tester.getRect(find.byType(SearchControl));
  expect(search.overlaps(frame), isFalse, reason: '$search over $frame');

  // The sheet's top is capped at the safe area's top plus the frame's clearance.
  await tester.drag(
    find.bySemanticsLabel(Words.details),
    const Offset(0, -2000),
  );
  for (var turn = 0; turn < 20; turn += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  final sheet = tester.getRect(
    find.descendant(
      of: find.byType(DraggableScrollableSheet),
      matching: find.byType(ListView),
    ),
  );
  expect(
    sheet.top,
    greaterThanOrEqualTo(padding.top + watermarkClearance - 1e-6),
  );
  expect(sheet.overlaps(frame), isFalse, reason: '$sheet over $frame');
}

/// The journey's checks, in order.
Future<void> _walk(WidgetTester tester) async {
  // What the voice would say for each step of the demo's route, and for each waypoint it names.
  final demo = rest_schema.ItineraryWithDetails.fromJson(
    jsonDecode(await rootBundle.loadString(demoItineraryAsset)),
  );
  final route = readItineraryRoute(demo.segments, waypoints: demo.waypoints);
  final instructions = [
    for (final step in route?.steps ?? const <NavigationStep>[])
      stepInstruction(step),
  ];
  final sayable = {
    for (final instruction in instructions) sentence(instruction),
  };
  final passed = [
    for (final instruction in instructions)
      if (instruction.key == NavigationInstructionKey.waypoint) instruction,
  ];
  expect([for (final waypoint in passed) waypoint.name], _waypoints);
  final waypoints = {for (final waypoint in passed) sentence(waypoint)};

  await tester.pumpWidget(
    const TrailApp(
      settings: TrailSettings(replayMetersPerSecond: _replayMetersPerSecond),
    ),
  );

  // trail.notice, see: no publishable key is set.
  await _pumpUntil(tester, () => _marked('trail.notice').evaluate().isNotEmpty);
  expect(_marked('trail.notice'), findsOneWidget);

  // trail.profile, see: it draws the demo itinerary's elevation, no itinerary id being set. The
  // chart is drawn only over an elevation, and its node reads its word first, the places'
  // services and cut-offs it holds after it.
  final chart = find.descendant(
    of: _marked('trail.profile'),
    matching: find.bySemanticsLabel(
      RegExp('^${RegExp.escape(ElementsScope.standard.word('profile.chart'))}'),
    ),
  );
  await _pumpUntil(tester, () => chart.evaluate().isNotEmpty);
  expect(chart, findsOneWidget);

  // trail.replay, press: Replay is switched on.
  await tester.tap(_marked('trail.replay'));
  await tester.pump();
  expect(
    tester.getSemantics(_marked('trail.replay')),
    isSemantics(isToggled: true),
  );

  // trail.start, press: Start follows the demo, its segments joined into one route.
  await tester.tap(_marked('trail.start'));
  final sinceStart = clock.stopwatch()..start();

  // trail.instruction, read: an instruction is shown, in the wording the voice says.
  await _pumpUntil(tester, () => _instruction(tester) != null);
  final first = _instruction(tester);
  expect(first, isNotNull);
  expect(sayable, contains(first));

  // trail.instruction, read: a waypoint's instruction is shown, said with the waypoint key and
  // naming one of the journey's waypoints, read at each tenth of a second until the arrival.
  final shown = <String>{?first};
  await _pumpUntil(tester, () {
    if (_instruction(tester) case final said?) shown.add(said);
    return _marked('trail.arrived').evaluate().isNotEmpty;
  });
  expect(shown.intersection(waypoints), isNotEmpty, reason: '$shown');
  expect(sayable, containsAll(shown));

  // trail.arrived, see: within 30 s of the press on Start.
  expect(_marked('trail.arrived'), findsOneWidget);
  expect(sinceStart.elapsed, lessThanOrEqualTo(_arrivalWithin));

  // trail.stop, press: Stop ends the navigation, and Start is shown again.
  await tester.tap(_marked('trail.stop'));
  await _pumpUntil(
    tester,
    () => _marked('trail.start').evaluate().isNotEmpty,
    turns: 20,
  );
  expect(_marked('trail.start'), findsOneWidget);
  expect(_marked('trail.stop'), findsNothing);
  expect(_marked('trail.arrived'), findsNothing);
}
