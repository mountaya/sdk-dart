import 'dart:async';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// Two stretches east along the equator, followed as a departure and an
/// arrival.
const NavigationRoute _eastward = NavigationRoute(
  line: [
    [0, 0],
    [0.01, 0],
    [0.02, 0],
  ],
  duration: 1200,
);

final double _length = routeLengthMeters(_eastward.line);

/// A position [meters] north of the equator at [longitude].
List<double> _north(double longitude, double meters) => [
  longitude,
  meters / metersPerDegreeMeanSphere,
];

/// An engine started and answered with [route].
ScriptedNavigationEngine<String> _navigating([
  NavigationRoute route = _eastward,
]) {
  final engine = ScriptedNavigationEngine<String>()..start('summit');
  engine.sent.single.answer(route);
  return engine;
}

/// Every state [engine] reports from now on, as a listener sees them once the
/// event queue has run.
List<NavigationState> _recorded(NavigationEngine<String> engine) {
  final seen = <NavigationState>[];
  final listening = engine.subscribe().listen(seen.add);
  addTearDown(listening.cancel);
  return seen;
}

double _along(NavigationEngine<String> engine) =>
    engine.state.progress?.along ?? double.nan;

void main() {
  group('the engine contract', () {
    test('an engine is idle and asks for nothing until it is started', () {
      final engine = ScriptedNavigationEngine<String>();

      expect(engine.state, NavigationState.idle);
      expect(engine.sent, isEmpty);
    });

    test('a start routes, and the route that lands is followed by its '
        'steps', () {
      final engine = ScriptedNavigationEngine<String>()..start('summit');
      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.sent.single.request, 'summit');

      engine.sent.single.answer(_eastward);
      expect(engine.state.status, NavigationStatus.navigating);
      expect(identical(engine.state.route?.line, _eastward.line), isTrue);
      expect(engine.state.route?.steps.map((step) => step.maneuver), [
        rest_schema.ManeuverType.depart,
        rest_schema.ManeuverType.goal,
      ]);
    });

    // CONTRACT-GAPS: the arrival is raised where the traveller is on the
    // route and progress stands at its end.
    test('a traveller arrives on the route with progress at its end', () {
      final engine = _navigating()..setPosition(_north(0.005, 10));
      expect(engine.state.status, NavigationStatus.navigating);
      expect(engine.state.progress?.toArrival.duration, closeTo(900, 1e-6));

      // Past the end, and within the threshold of it: the foot stands on the
      // last vertex.
      engine.setPosition([0.0204, 0]);
      expect(engine.state.status, NavigationStatus.arrived);
      expect(
        engine.state.progress?.toArrival,
        const NavigationRemainder(distance: 0, duration: 0),
      );
    });

    test('a traveller who stops short never arrives', () {
      final engine = _navigating()..setPosition([0.0199, 0]);

      expect(engine.state.status, NavigationStatus.navigating);
      expect(engine.state.progress?.toArrival.distance, greaterThan(0));
    });

    test('a traveller off the route at its end has not arrived', () {
      final engine = _navigating()..setPosition(_north(0.02, 60));

      expect(engine.state.status, NavigationStatus.offRoute);
      expect(engine.state.progress?.toArrival.distance, 0);
    });

    // CONTRACT-GAPS: progress is read on every position while a route is
    // held, so a far-off position can push it ahead for good, since progress
    // never moves back.
    test('progress is read on every position while a route is held', () {
      final engine = _navigating()..setPosition(_north(0.019, 200));
      final pushed = _along(engine);
      expect(engine.state.status, NavigationStatus.offRoute);
      expect(pushed, closeTo(_length * 0.95, 1));

      engine
        ..reroute('from here')
        ..setPosition(_north(0.019, 300));
      expect(engine.state.status, NavigationStatus.rerouting);
      expect(_along(engine), closeTo(pushed, 1e-6));

      engine.sent.last.fail(StateError('no signal'));
      engine.setPosition([0.005, 0]);
      expect(engine.state.status, NavigationStatus.navigating);
      expect(_along(engine), closeTo(pushed, 1e-6));
    });

    // CONTRACT-GAPS: the host asks for a new route through `reroute`, and
    // nothing asks on its own.
    test('a new route is asked for by reroute alone, and only off the '
        'route', () {
      final engine = _navigating()..reroute('on the route');
      expect(engine.sent, hasLength(1));

      engine
        ..setPosition(_north(0.01, 200))
        ..setPosition(_north(0.01, 300));
      expect(engine.state.status, NavigationStatus.offRoute);
      expect(engine.sent, hasLength(1), reason: 'none leaves on its own');

      engine
        ..reroute('from here')
        ..reroute('from here, again');
      expect(engine.state.status, NavigationStatus.rerouting);
      expect(engine.sent.map((sent) => sent.request), ['summit', 'from here']);

      final failure = StateError('no signal');
      engine.sent.last.fail(failure);
      expect(engine.state.status, NavigationStatus.offRoute);
      expect(
        engine.state.error,
        isA<RouteFailedNavigationError>().having(
          (error) => error.cause,
          'cause',
          same(failure),
        ),
      );
      expect(identical(engine.state.route?.line, _eastward.line), isTrue);
      expect(engine.sent, hasLength(2), reason: 'a failed reroute is kept');

      engine.reroute('from here, once more');
      expect(engine.sent, hasLength(3));
    });

    test('a new route that lands is followed, and the last position read on '
        'it', () {
      final engine = _navigating();
      final from = _north(0.01, 200);
      engine
        ..setPosition(from)
        ..reroute('from here')
        ..setPosition(_north(0.01, 0));
      expect(
        engine.state.status,
        NavigationStatus.rerouting,
        reason: 'a position moves nothing while a new route is awaited',
      );

      final back = NavigationRoute(
        line: [
          _north(0.01, 200),
          [0.02, 0],
        ],
        duration: 600,
      );
      engine.setPosition(from);
      engine.sent.last.answer(back);

      expect(engine.state.status, NavigationStatus.navigating);
      expect(identical(engine.state.route?.line, back.line), isTrue);
      expect(engine.state.progress?.along, 0);
      expect(engine.state.error, isNull);
    });

    test('a position stated with no route is kept, and read on the route '
        'that lands next', () {
      final engine = ScriptedNavigationEngine<String>()
        ..setPosition([0.005, 0]);
      expect(engine.state.progress, isNull);

      engine.start('summit');
      engine.sent.single.answer(_eastward);
      expect(_along(engine), closeTo(_length / 4, 1e-6));
    });

    test('a position is copied as it is stated', () {
      final engine = ScriptedNavigationEngine<String>();
      final fix = <double>[0.005, 0, 1200];

      engine.setPosition(fix);
      fix[0] = 0.015;
      engine.start('summit');
      engine.sent.single.answer(_eastward);

      expect(_along(engine), closeTo(_length / 4, 1e-6));
    });

    test('a start made in flight is sent once the answer lands, and only the '
        'newest is followed', () {
      final engine = ScriptedNavigationEngine<String>()
        ..start('a')
        ..start('b')
        ..start('c');
      expect(engine.sent.map((sent) => sent.request), ['a']);

      engine.sent[0].answer(_eastward);
      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.sent.map((sent) => sent.request), ['a', 'c']);

      const newest = NavigationRoute(
        line: [
          [1, 1],
        ],
      );
      engine.sent[1].answer(newest);
      expect(identical(engine.state.route?.line, newest.line), isTrue);
    });

    test('a stop abandons what is in flight and drops its late answer', () {
      final engine = ScriptedNavigationEngine<String>()
        ..start('a')
        ..stop();
      expect(engine.sent[0].isAbandoned, isTrue);
      expect(engine.state.status, NavigationStatus.idle);

      engine.start('b');
      expect(engine.sent, hasLength(2), reason: 'sent at once');

      engine.sent[0].answer(_eastward);
      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.state.route, isNull);
    });

    test('a first route that fails leaves nothing to follow', () {
      final engine = ScriptedNavigationEngine<String>()..start('summit');
      final offline = StateError('offline');
      engine.sent.single.fail(offline);

      expect(engine.state.status, NavigationStatus.failed);
      expect(
        engine.state.error,
        isA<RouteFailedNavigationError>().having(
          (error) => error.cause,
          'cause',
          same(offline),
        ),
      );
    });

    test('a route whose line holds no vertex fails', () {
      final engine = ScriptedNavigationEngine<String>()..start('summit');
      engine.sent.single.answer(const NavigationRoute(line: []));

      expect(engine.state.status, NavigationStatus.failed);
      expect(engine.state.error, isA<EmptyRouteNavigationError>());
    });

    // CONTRACT-GAPS: the failure stands through positions and a reroute, and
    // a start or a route that lands clears it.
    test('the error stands until a start or a route that lands', () {
      final engine = _navigating()
        ..setPosition(_north(0.01, 200))
        ..reroute('from here');
      engine.sent.last.fail(StateError('no signal'));

      engine.setPosition(_north(0.01, 0));
      expect(engine.state.status, NavigationStatus.navigating);
      expect(engine.state.error, isA<RouteFailedNavigationError>());

      engine.start('elsewhere');
      expect(engine.state.error, isNull);

      engine.sent.last.fail(StateError('offline'));
      expect(engine.state.error, isA<RouteFailedNavigationError>());
      engine.start('again');
      engine.sent.last.answer(_eastward);
      expect(engine.state.error, isNull);
    });

    // CONTRACT-GAPS: a stop forgets the route and keeps the last position.
    test('a stop keeps the last position for the next route', () {
      final engine = _navigating()
        ..setPosition([0.005, 0])
        ..stop();
      expect(engine.state, NavigationState.idle);

      engine.start('again');
      engine.sent.last.answer(_eastward);
      expect(_along(engine), closeTo(_length / 4, 1e-6));
    });

    // CONTRACT-GAPS: a position that names no place is refused, the error
    // naming the value.
    test('a position that names no place is refused by its value', () {
      final engine = _navigating();

      expect(
        () => engine.setPosition([double.nan, 45]),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'position')
              .having(
                (error) => error.invalidValue,
                'invalidValue',
                orderedEquals(<Object>[isNaN, 45]),
              ),
        ),
      );
      expect(() => engine.setPosition([6]), throwsArgumentError);
      expect(
        () => engine.setPosition([6, double.infinity]),
        throwsArgumentError,
      );
      expect(engine.state.progress, isNull);
    });

    test('after a close every command does nothing, and a late answer is '
        'dropped', () {
      final engine = ScriptedNavigationEngine<String>()
        ..start('summit')
        ..close();
      expect(engine.sent.single.isAbandoned, isTrue);

      engine.sent.single.answer(_eastward);
      engine
        ..start('again')
        ..reroute('again')
        ..setPosition([double.nan, 0])
        ..stop()
        ..close();

      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.sent, hasLength(1));
    });
  });

  // CONTRACT-GAPS: what an engine reports and when.
  group('what the states report', () {
    test('a route that lands is reported, then the position held is read on '
        'it', () async {
      final engine = ScriptedNavigationEngine<String>();
      final seen = _recorded(engine);

      engine
        ..setPosition([0.005, 0])
        ..start('summit');
      engine.sent.single.answer(_eastward);
      await pumpEventQueue();

      expect(seen.map((state) => state.status), [
        NavigationStatus.routing,
        NavigationStatus.navigating,
        NavigationStatus.navigating,
      ]);
      expect(seen[1].progress, isNull);
      expect(seen[2].progress?.along, closeTo(_length / 4, 1e-6));
    });

    test('each command reports one state at most, and only a change', () async {
      final engine = _navigating();
      final seen = _recorded(engine);

      engine
        ..setPosition([0.005, 0])
        ..setPosition([0.005, 0])
        ..reroute('on the route')
        ..setPosition([0.0204, 0])
        ..stop()
        ..stop();
      await pumpEventQueue();

      expect(seen.map((state) => state.status), [
        NavigationStatus.navigating,
        NavigationStatus.arrived,
        NavigationStatus.idle,
      ]);
      expect(seen.last, NavigationState.idle);
    });

    test('a reroute reports rerouting, then the new route, then its '
        'reading', () async {
      final engine = _navigating()..setPosition(_north(0.01, 200));
      final before = engine.state;
      final seen = _recorded(engine);

      engine.reroute('from here');
      engine.sent.last.answer(
        NavigationRoute(
          line: [
            _north(0.01, 200),
            [0.02, 0],
          ],
          duration: 600,
        ),
      );
      await pumpEventQueue();

      expect(before.status, NavigationStatus.offRoute);
      expect(seen.map((state) => state.status), [
        NavigationStatus.rerouting,
        NavigationStatus.navigating,
        NavigationStatus.navigating,
      ]);
      expect(seen[0].route, before.route);
      expect(seen[0].progress, before.progress);
      expect(seen[1].progress, isNull);
      expect(seen[2].progress?.along, 0);
    });

    // CONTRACT-GAPS: `close()` ends every stream `subscribe()` returned, and a
    // stream taken after it delivers the last state and ends.
    test('a close ends every stream, and one taken after it delivers the '
        'last state and ends', () async {
      final engine = _navigating();
      final seen = <NavigationState>[];
      final ended = Completer<void>();
      final listening = engine.subscribe().listen(
        seen.add,
        onDone: ended.complete,
      );
      addTearDown(listening.cancel);

      engine
        ..setPosition([0.005, 0])
        ..close();
      await ended.future;
      expect(seen, hasLength(1));
      final last = engine.state;
      expect(seen.single, last);

      expect(await engine.subscribe().toList(), [last]);
      expect(engine.state, same(last));
    });
  });

  group('the scripted requests', () {
    test('each request is kept in the order it left with what the app '
        'asked', () {
      final engine = _navigating()
        ..setPosition(_north(0.01, 200))
        ..reroute('from here');

      expect(engine.sent.map((sent) => sent.request), ['summit', 'from here']);
      expect(engine.sent[0].isAnswered, isTrue);
      expect(engine.sent[1].isAnswered, isFalse);
    });

    test('a request is answered once', () {
      final engine = ScriptedNavigationEngine<String>()..start('summit');
      engine.sent.single.answer(_eastward);

      expect(
        () => engine.sent.single.answer(_eastward),
        throwsA(isA<ScriptedAnswerError>()),
      );
      expect(
        () => engine.sent.single.fail(StateError('late')),
        throwsStateError,
      );
      expect(engine.state.error, isNull);
    });

    test('a replaced request is not abandoned, and its answer sends the one '
        'waiting', () {
      final engine = ScriptedNavigationEngine<String>()
        ..start('a')
        ..start('b');
      engine.sent[0].answer(_eastward);

      expect(engine.sent[0].isAbandoned, isFalse);
      expect(engine.sent.map((sent) => sent.request), ['a', 'b']);
      expect(engine.state.route, isNull);
    });

    test('the sent list is a snapshot', () {
      final engine = ScriptedNavigationEngine<String>()..start('a');
      final before = engine.sent;
      engine
        ..stop()
        ..start('b');

      expect(before, hasLength(1));
      expect(engine.sent, hasLength(2));
      expect(() => before.add(before.single), throwsUnsupportedError);
    });
  });
}
