import 'dart:async';

import 'package:clock/clock.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/engines/measure_probe.dart';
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

/// The measurements a followed route's line may cost: one, as the route is followed.
///
/// A measurement is a haversine per vertex of the whole route, and a position arrives on every
/// fix, so a line measured per fix pays for its whole length again on every fix.
const int routeMeasureBudget = 1;

/// The position at [longitude] on the equator, moved [meters] north on the mean sphere.
List<double> _north(double longitude, double meters) => [
  longitude,
  meters / 111195.0797,
];

/// One request a [_Source] was asked, and the completer that answers it.
typedef _Asked = ({
  String request,
  AbortSignal signal,
  Completer<NavigationRoute> answer,
});

/// A route source whose every request a test answers, through [asked].
final class _Source {
  final List<_Asked> asked = [];

  Future<NavigationRoute> call(String request, AbortSignal signal) {
    final answer = Completer<NavigationRoute>();
    asked.add((request: request, signal: signal, answer: answer));
    return answer.future;
  }
}

void main() {
  group('built over a route source', () {
    test('it asks the source with each request and a signal, and follows the '
        'route it answers', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('summit');

      expect(engine.state.status, NavigationStatus.routing);
      expect(source.asked.single.request, 'summit');
      expect(source.asked.single.signal.isAborted, isFalse);

      source.asked.single.answer.complete(_eastward);
      await pumpEventQueue();
      expect(engine.state.status, NavigationStatus.navigating);
      expect(identical(engine.state.route?.line, _eastward.line), isTrue);
      engine.close();
    });

    test('what the source fails with, or throws, is the navigation\'s '
        'error', () async {
      final failure = StateError('offline');
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('summit');
      source.asked.single.answer.completeError(failure);
      await pumpEventQueue();

      expect(engine.state.status, NavigationStatus.failed);
      expect(engine.state.error, _failedWith(failure));
      expect(
        (engine.state.error as RouteFailedNavigationError?)?.stackTrace,
        isNotNull,
      );

      final thrown = ArgumentError('refused at once');
      final throwing = RouteFollowingEngine<String>(
        route: (request, signal) => throw thrown,
      )..start('summit');
      await pumpEventQueue();
      expect(throwing.state.status, NavigationStatus.failed);
      expect(throwing.state.error, _failedWith(thrown));
    });

    test('a failure the source meets while it is still asked, an abort of '
        'its own, is its failure', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('summit');
      const timedOut = AbortedException();
      source.asked.single.answer.completeError(timedOut);
      await pumpEventQueue();

      expect(engine.state.error, _failedWith(timedOut));
    });

    test('a stop aborts the signal in flight and drops its answer', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('a')
        ..start('b')
        ..stop();

      expect(source.asked.single.signal.isAborted, isTrue);
      expect(source.asked, hasLength(1), reason: 'the one waiting is dropped');

      engine.start('c');
      expect(source.asked, hasLength(2), reason: 'sent at once');
      expect(source.asked[1].signal.isAborted, isFalse);

      source.asked[0].answer.complete(_eastward);
      await pumpEventQueue();
      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.state.route, isNull);

      source.asked[1].answer.complete(_eastward);
      await pumpEventQueue();
      expect(engine.state.status, NavigationStatus.navigating);
    });

    test('a close aborts the signal in flight and drops its answer, even a '
        'failure', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('summit')
        ..close();

      expect(source.asked.single.signal.isAborted, isTrue);
      source.asked.single.answer.completeError(
        source.asked.single.signal.reason ?? const AbortedException(),
      );
      await pumpEventQueue();
      expect(engine.state.status, NavigationStatus.routing);
      expect(engine.state.error, isNull);
    });

    test('an answer the request in flight gives is dropped for the one '
        'waiting, which is sent in its place', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('a')
        ..start('b')
        ..start('c');
      expect(source.asked.map((asked) => asked.request), ['a']);

      source.asked[0].answer.complete(_eastward);
      await pumpEventQueue();
      expect(source.asked.map((asked) => asked.request), ['a', 'c']);
      expect(source.asked[0].signal.isAborted, isFalse);
      expect(engine.state.status, NavigationStatus.routing);
      engine.close();
    });

    test('nothing it decides reads the time', () async {
      final source = _Source();
      await withClock(Clock(() => fail('the engine read the clock')), () async {
        final engine = RouteFollowingEngine<String>(route: source.call)
          ..setPosition([0.005, 0])
          ..start('summit');
        source.asked.single.answer.complete(_eastward);
        await pumpEventQueue();
        engine
          ..setPosition([0.0204, 0])
          ..stop()
          ..close();
        expect(engine.state, NavigationState.idle);
      });
    });
  });

  group('onChanged', () {
    test('is told each state inline, in order, before the command that made '
        'it returns and before any listener', () async {
      final told = <NavigationState>[];
      final heard = <NavigationState>[];
      final source = _Source();
      RouteFollowingEngine<String>? engine;
      engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) {
          expect(heard, isNot(contains(state)), reason: 'told first');
          expect(engine?.state, same(state));
          told.add(state);
        },
      );
      final listening = engine.subscribe().listen(heard.add);
      addTearDown(listening.cancel);

      engine.setPosition([0.005, 0]);
      expect(told, isEmpty, reason: 'nothing changed with no route');
      engine.start('summit');
      expect(told.map((state) => state.status), [NavigationStatus.routing]);
      expect(heard, isEmpty, reason: 'a listener is told later');

      source.asked.single.answer.complete(_eastward);
      await pumpEventQueue();
      expect(told.map((state) => state.status), [
        NavigationStatus.routing,
        NavigationStatus.navigating,
        NavigationStatus.navigating,
      ]);
      expect(heard, told);
      engine.close();
    });

    test('a command it makes is handed on after the state it was told, to it '
        'and to every listener', () async {
      final told = <NavigationStatus>[];
      final heard = <NavigationStatus>[];
      final source = _Source();
      RouteFollowingEngine<String>? engine;
      engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) {
          told.add(state.status);
          if (state.status == NavigationStatus.routing) engine?.stop();
        },
      );
      final listening = engine.subscribe().listen(
        (state) => heard.add(state.status),
      );
      addTearDown(listening.cancel);

      engine.start('summit');
      expect(told, [NavigationStatus.routing, NavigationStatus.idle]);
      expect(engine.state, NavigationState.idle);
      expect(
        source.asked,
        isEmpty,
        reason: 'a stop made on routing abandons the request before it leaves',
      );
      await pumpEventQueue();
      expect(heard, told);
      expect(source.asked, isEmpty);
    });

    test('a request leaves once the state that asked for it was handed on, '
        'within the command', () {
      final askedWhenTold = <int>[];
      final source = _Source();
      final engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) => askedWhenTold.add(source.asked.length),
      );

      engine.start('summit');
      expect(askedWhenTold, [0], reason: 'told routing before it is asked');
      expect(source.asked.single.request, 'summit');
      expect(source.asked.single.signal.isAborted, isFalse);
      engine.close();
    });

    test(
      'a request a command it makes asks for leaves once that command\'s '
      'state was handed on, so a stop made on that state abandons it too',
      () {
        final told = <NavigationStatus>[];
        final source = _Source();
        var routed = 0;
        RouteFollowingEngine<String>? engine;
        engine = RouteFollowingEngine<String>(
          route: source.call,
          onChanged: (state) {
            told.add(state.status);
            if (state.status != NavigationStatus.routing) return;
            routed += 1;
            engine?.stop();
            if (routed == 1) engine?.start('again');
          },
        );

        engine.start('summit');
        expect(told, [
          NavigationStatus.routing,
          NavigationStatus.idle,
          NavigationStatus.routing,
          NavigationStatus.idle,
        ]);
        expect(source.asked, isEmpty);
        engine.start('at last');
        expect(
          source.asked,
          isEmpty,
          reason: 'its routing state is stopped too',
        );
        engine.close();
      },
    );

    test('what it throws leaves the request it was told the state of to '
        'leave', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) {
          if (state.status == NavigationStatus.routing) {
            throw StateError('the host failed');
          }
        },
      );

      expect(() => engine.start('summit'), throwsStateError);
      expect(source.asked.single.request, 'summit');
      expect(source.asked.single.signal.isAborted, isFalse);

      source.asked.single.answer.complete(_eastward);
      await pumpEventQueue();
      expect(engine.state.status, NavigationStatus.navigating);
      engine.close();
    });

    test('what it throws passes through the command, and the states after it '
        'reach the listeners untold', () async {
      final told = <NavigationStatus>[];
      final heard = <NavigationStatus>[];
      RouteFollowingEngine<String>? engine;
      engine = RouteFollowingEngine<String>(
        route: _Source().call,
        onChanged: (state) {
          told.add(state.status);
          if (state.status == NavigationStatus.routing) {
            engine?.stop();
            throw StateError('the host failed');
          }
        },
      );
      final listening = engine.subscribe().listen(
        (state) => heard.add(state.status),
      );
      addTearDown(listening.cancel);

      expect(() => engine?.start('summit'), throwsStateError);
      expect(told, [NavigationStatus.routing]);
      expect(engine.state, NavigationState.idle);
      await pumpEventQueue();
      expect(heard, [NavigationStatus.routing, NavigationStatus.idle]);
    });

    test('a close it makes abandons the request and reports nothing more, the '
        'state it was told included', () async {
      final heard = <NavigationState>[];
      var ended = false;
      final source = _Source();
      RouteFollowingEngine<String>? engine;
      engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) => engine?.close(),
      );
      final listening = engine.subscribe().listen(
        heard.add,
        onDone: () => ended = true,
      );
      addTearDown(listening.cancel);

      engine.start('summit');
      expect(
        source.asked,
        isEmpty,
        reason: 'a close made on routing abandons the request before it leaves',
      );
      await pumpEventQueue();
      expect(heard, isEmpty);
      expect(ended, isTrue);
      expect(engine.state.status, NavigationStatus.routing);
      expect(source.asked, isEmpty);
    });

    test('a close it makes on a route that lands ends the reading of the '
        'position held', () async {
      final told = <NavigationState>[];
      final source = _Source();
      RouteFollowingEngine<String>? engine;
      engine = RouteFollowingEngine<String>(
        route: source.call,
        onChanged: (state) {
          told.add(state);
          if (state.route != null) engine?.close();
        },
      );

      engine
        ..setPosition([0.005, 0])
        ..start('summit');
      source.asked.single.answer.complete(_eastward);
      await pumpEventQueue();

      expect(told.map((state) => state.status), [
        NavigationStatus.routing,
        NavigationStatus.navigating,
      ]);
      expect(engine.state, told.last);
      expect(engine.state.progress, isNull);
    });
  });

  // CONTRACT-GAPS, `geo.navigation.status`: the failure stands through
  // positions and a reroute, and a start or a route that lands clears it.
  group('a failure', () {
    test(
      'stands through a reroute, and the route that lands clears it',
      () async {
        final source = _Source();
        final engine = RouteFollowingEngine<String>(route: source.call)
          ..start('summit');
        source.asked.single.answer.complete(_eastward);
        await pumpEventQueue();
        final away = <double>[0.01, 200 / metersPerDegreeMeanSphere];
        engine
          ..setPosition(away)
          ..reroute('from here');
        final failure = StateError('no signal');
        source.asked.last.answer.completeError(failure);
        await pumpEventQueue();
        expect(engine.state.status, NavigationStatus.offRoute);
        expect(engine.state.error, _failedWith(failure));

        engine.reroute('from here, again');
        expect(engine.state.status, NavigationStatus.rerouting);
        expect(engine.state.error, _failedWith(failure));

        source.asked.last.answer.complete(
          NavigationRoute(
            line: [
              away,
              [0.02, 0],
            ],
            duration: 600,
          ),
        );
        await pumpEventQueue();
        expect(engine.state.status, NavigationStatus.navigating);
        expect(engine.state.error, isNull);
        engine.close();
      },
    );

    // `geo.navigation.engine-walk`: a failure is identified where the engine
    // records it, so two reroutes failing with the very same object are two
    // failures, and the states holding them two states.
    test('recorded twice of one thrown object is two failures', () async {
      final source = _Source();
      final engine = RouteFollowingEngine<String>(route: source.call)
        ..start('summit');
      source.asked.single.answer.complete(_eastward);
      await pumpEventQueue();
      engine
        ..setPosition(<double>[0.01, 200 / metersPerDegreeMeanSphere])
        ..reroute('from here');
      final failure = StateError('no signal');
      source.asked.last.answer.completeError(failure);
      await pumpEventQueue();
      final first = engine.state;

      engine.reroute('from here, again');
      source.asked.last.answer.completeError(failure);
      await pumpEventQueue();
      final second = engine.state;

      expect(second.status, first.status);
      expect(second.progress, first.progress);
      expect(second.error, _failedWith(failure));
      expect(first.error, _failedWith(failure));
      expect(second.error == first.error, isFalse);
      expect(second == first, isFalse);

      final empty = <NavigationState>[];
      engine.reroute('a third time');
      source.asked.last.answer.complete(const NavigationRoute(line: []));
      await pumpEventQueue();
      empty.add(engine.state);
      engine.reroute('a fourth time');
      source.asked.last.answer.complete(const NavigationRoute(line: []));
      await pumpEventQueue();
      empty.add(engine.state);
      expect(empty.first.error, isA<EmptyRouteNavigationError>());
      expect(empty.last.error, isA<EmptyRouteNavigationError>());
      expect(empty.first == empty.last, isFalse);
      engine.close();
    });
  });
  group('hot-path budgets', () {
    test('hot-path budget route-measure: thirty fixes along a route, a '
        'reroute and thirty fixes along the new one measure each line at most '
        'routeMeasureBudget times, and nothing else', () async {
      // Thirty stretches east along the equator, followed from the first fix on. Neither route
      // states steps, so each is followed as a departure the length of its line and an arrival.
      final out = NavigationRoute(
        line: [
          for (var vertex = 0; vertex <= 30; vertex += 1) [vertex * 0.001, 0],
        ],
        duration: 1800,
      );
      final back = NavigationRoute(
        line: [_north(0.028, 300), _north(0.04, 300)],
        duration: 600,
      );
      // Every line measured while the engine works, each the very list it was handed.
      final probe = MeasureProbe();
      await probe.inside(() async {
        final source = _Source();
        final engine = RouteFollowingEngine<String>(route: source.call)
          ..start('summit');
        addTearDown(engine.close);
        source.asked.single.answer.complete(out);
        await pumpEventQueue();

        // Thirty fixes along the way out, 5 m north of it, the progress moving on at each.
        final alongs = <double>[];
        for (var fix = 1; fix <= 30; fix += 1) {
          engine.setPosition(_north(fix * 0.0009, 5));
          alongs.add(engine.state.progress?.along ?? double.nan);
        }
        expect(engine.state.status, NavigationStatus.navigating);
        for (var fix = 1; fix < alongs.length; fix += 1) {
          expect(alongs[fix], greaterThan(alongs[fix - 1]));
        }
        final departure = engine.state.route?.steps.first.distance;
        expect(departure, engine.state.route?.measured.last);

        // Off the route: a new one asked for and followed, then thirty fixes along it to its end.
        engine.setPosition(back.line.first);
        expect(engine.state.status, NavigationStatus.offRoute);
        engine.reroute('from here');
        source.asked.last.answer.complete(back);
        await pumpEventQueue();
        for (var fix = 1; fix <= 30; fix += 1) {
          engine.setPosition(_north(0.028 + fix * 0.0004, 300));
        }
        expect(engine.state.status, NavigationStatus.arrived);
        expect(identical(engine.state.route?.line, back.line), isTrue);
      });

      // Each line followed was measured once, for its departure's length and its readings alike:
      // the count is the budget, and the proof that each was measured at all. Nothing else was,
      // the line already left least of all.
      expect(
        probe.lines.where((line) => identical(line, out.line)),
        hasLength(routeMeasureBudget),
      );
      expect(
        probe.lines.where((line) => identical(line, back.line)),
        hasLength(routeMeasureBudget),
      );
      expect(probe.lines, hasLength(2 * routeMeasureBudget));
    });
  });
}

/// A route source's failure carrying [cause], the very object it threw.
Matcher _failedWith(Object cause) => isA<RouteFailedNavigationError>().having(
  (failure) => failure.cause,
  'cause',
  same(cause),
);
