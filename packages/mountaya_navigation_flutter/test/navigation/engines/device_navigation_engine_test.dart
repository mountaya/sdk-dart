import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart' show AbortSignal;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

/// Two stretches east along the equator, about 2.2 km, followed as a departure and an arrival.
const NavigationRoute _eastward = NavigationRoute(
  line: [
    [0, 0],
    [0.01, 0],
    [0.02, 0],
  ],
  duration: 1200,
);

/// A route that leaves from 200 m north of the eastward route's middle and rejoins it at its end.
const NavigationRoute _detour = NavigationRoute(
  line: [
    [0.01, 0.0018],
    [0.02, 0],
  ],
  duration: 900,
);

/// A route that departs east for about 1.1 km, turns north for as long, and arrives at its end.
const NavigationRoute _turning = NavigationRoute(
  line: [
    [0, 0],
    [0.01, 0],
    [0.01, 0.01],
  ],
  steps: [
    NavigationStep(
      fromIndex: 0,
      toIndex: 1,
      maneuver: rest_schema.ManeuverType.depart,
      name: 'Chemin',
    ),
    NavigationStep(
      fromIndex: 1,
      toIndex: 2,
      maneuver: rest_schema.ManeuverType.turnLeft,
      name: 'Sentier',
    ),
    NavigationStep(
      fromIndex: 2,
      toIndex: 2,
      maneuver: rest_schema.ManeuverType.goal,
    ),
  ],
);

/// The turning route's line, its steps written by [maneuvers], each a step of no name over the
/// vertices it names: the maneuvers on one vertex written as steps of one vertex.
NavigationRoute _cornered(
  List<(int, int, rest_schema.ManeuverType)> maneuvers,
) => NavigationRoute(
  line: _turning.line,
  steps: [
    for (final (from, to, maneuver) in maneuvers)
      NavigationStep(fromIndex: from, toIndex: to, maneuver: maneuver),
  ],
);

/// A position [meters] north of the equator at [longitude].
List<double> _north(double longitude, double meters) => [
  longitude,
  meters / metersPerDegreeMeanSphere,
];

/// A position [meters] west of the turning route's turn, on its first step.
List<double> _beforeTurn(double meters) => [
  0.01 - meters / metersPerDegreeMeanSphere,
  0,
];

/// What a test's route source throws for a request it holds no route for.
final class _NoRoute implements Exception {
  const _NoRoute(this.request);

  final String request;
}

/// A route source answering [routes] by request, in a later microtask.
NavigationRouteSource<String> _source(Map<String, NavigationRoute> routes) =>
    (String request, AbortSignal signal) async =>
        routes[request] ?? (throw _NoRoute(request));

/// A voice that keeps every instruction it is handed, and counts each hush: an app's own voice.
final class _RecordingVoice implements NavigationVoice {
  final List<NavigationInstruction> said = [];
  int hushed = 0;

  List<NavigationInstructionKey> get keys => [
    for (final instruction in said) instruction.key,
  ];

  @override
  void say(NavigationInstruction instruction) => said.add(instruction);

  @override
  void hush() => hushed += 1;
}

/// A source that keeps what a navigation asks of it, and states a position when the test says,
/// as the device would.
final class _ScriptedLocation extends LocationSource {
  int started = 0;
  int stopped = 0;
  final List<FollowedRoute?> followed = [];
  void Function(List<double> position)? _deliver;

  @override
  void start(void Function(List<double> position) deliver) {
    started += 1;
    _deliver = deliver;
  }

  @override
  void stop() {
    stopped += 1;
    _deliver = null;
  }

  @override
  void follow(FollowedRoute? route) => followed.add(route);

  /// Hands [position] to the navigation, and answers false where the source is not started.
  bool state(List<double> position) {
    final deliver = _deliver;
    if (deliver == null) return false;
    deliver(position);
    return true;
  }
}

/// A source that states [position] the moment it is told of a route, as an app's own source that
/// reads where the traveller stands at once may.
final class _EagerLocation extends LocationSource {
  _EagerLocation(this.position);

  final List<double> position;
  void Function(List<double> position)? _deliver;

  @override
  void start(void Function(List<double> position) deliver) =>
      _deliver = deliver;

  @override
  void stop() => _deliver = null;

  @override
  void follow(FollowedRoute? route) {
    if (route != null) _deliver?.call(position);
  }
}

/// Every position 5 m apart along [line], from its start to its end.
List<List<double>> _walk(List<List<double>> line, {double every = 5}) {
  final length = routeLengthMeters(line);
  return [
    for (var meters = 0.0; meters < length; meters += every)
      positionAtMeters(line, meters),
    positionAtMeters(line, length),
  ];
}

void main() {
  test('its states are the machine\'s for the same journey, a reroute and an '
      'arrival in it', () {
    fakeAsync((async) {
      final routes = {'summit': _eastward, 'from-here': _detour};
      final device = DeviceNavigationEngine<String>(route: _source(routes));
      final machine = RouteFollowingEngine<String>(route: _source(routes));
      final fromDevice = <NavigationState>[];
      final fromMachine = <NavigationState>[];
      var deviceDone = false;
      final listeningToDevice = device.subscribe().listen(
        fromDevice.add,
        onDone: () => deviceDone = true,
      );
      final listeningToMachine = machine.subscribe().listen(fromMachine.add);

      void both(void Function(NavigationEngine<String> engine) command) {
        command(device);
        command(machine);
        async.flushMicrotasks();
        expect(device.state, machine.state);
      }

      both((engine) => engine.start('summit'));
      both((engine) => engine.setPosition(_north(0.005, 10)));
      both((engine) => engine.setPosition(_north(0.01, 200)));
      both((engine) => engine.reroute('from-here'));
      both((engine) => engine.setPosition([0.02, 0]));
      both((engine) => engine.stop());
      both((engine) => engine.close());

      expect(fromDevice, fromMachine);
      expect(fromDevice.map((state) => state.status), [
        NavigationStatus.routing,
        NavigationStatus.navigating,
        NavigationStatus.navigating,
        NavigationStatus.offRoute,
        NavigationStatus.rerouting,
        NavigationStatus.navigating,
        NavigationStatus.navigating,
        NavigationStatus.arrived,
        NavigationStatus.idle,
      ]);
      expect(deviceDone, isTrue);
      unawaited(listeningToMachine.cancel());
      unawaited(listeningToDevice.cancel());
    });
  });

  test('the location source runs from the first start to a stop, and each '
      'position it states is read', () {
    fakeAsync((async) {
      final location = _ScriptedLocation();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward}),
        location: location,
      );

      device
        ..start('summit')
        ..start('summit');
      expect(location.started, 1);
      async.flushMicrotasks();
      expect(location.state(_north(0.005, 10)), isTrue);
      expect(device.state.progress?.along, greaterThan(0));
      expect(
        () => location.state([double.nan, 0]),
        throwsArgumentError,
        reason: 'a position the engine refuses is thrown back to the source',
      );

      device.stop();
      expect(location.stopped, 1);
      expect(location.state(_north(0.006, 10)), isFalse);
      device.start('summit');
      expect(location.started, 2);
      device.close();
      expect(location.stopped, 2);
    });
  });

  test('the source is told of each route once the engine follows it, and of '
      'none where it follows none', () {
    fakeAsync((async) {
      final location = _ScriptedLocation();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward, 'from-here': _detour}),
        location: location,
      );
      final heard = <int>[];
      final listening = device.subscribe().listen(
        (_) => heard.add(location.followed.length),
      );

      device.start('summit');
      expect(location.followed, isEmpty);
      async.flushMicrotasks();
      expect(location.followed, [device.state.route]);
      expect(location.followed.single?.line, _eastward.line);

      device
        ..setPosition(_north(0.01, 200))
        ..reroute('from-here');
      async.flushMicrotasks();
      expect(location.followed, hasLength(2));
      expect(location.followed.last?.line, _detour.line);

      device.start('summit');
      expect(location.followed.last, isNull, reason: 'a new start drops it');
      async.flushMicrotasks();
      device.stop();
      expect(location.followed.last, isNull);
      async.flushMicrotasks();
      // Each reader heard the route land after the source was told of it.
      expect(heard[1], 1);
      device.close();
      unawaited(listening.cancel());
    });
  });

  test('a source that states a position as it is told of a route is read on '
      'that route', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward}),
        location: _EagerLocation(_north(0.005, 10)),
        voice: voice,
      );

      device.start('summit');
      async.flushMicrotasks();

      expect(device.state.status, NavigationStatus.navigating);
      expect(device.state.progress?.along, closeTo(556, 1));
      expect(voice.keys, [NavigationInstructionKey.departPlain]);
      device.close();
    });
  });

  test('each maneuver is said once, in the order the route reaches them', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        voice: voice,
      );

      device.start('summit');
      async.flushMicrotasks();
      expect(voice.keys, [
        NavigationInstructionKey.depart,
      ], reason: 'the departure is said as the route lands');
      for (final position in _walk(_turning.line)) {
        device.setPosition(position);
      }

      expect(device.state.status, NavigationStatus.arrived);
      expect(voice.keys, [
        NavigationInstructionKey.depart,
        NavigationInstructionKey.turnLeft,
        NavigationInstructionKey.goalPlain,
      ]);
      expect(voice.said.map((instruction) => instruction.name), [
        'Chemin',
        'Sentier',
        null,
      ]);
      device.close();
    });
  });

  test('a maneuver is said 55 m before it, as the 50 m lead and its 5 m '
      'slack place it', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();

      device.setPosition(_beforeTurn(55.5));
      expect(device.state.progress?.toManeuver.distance, closeTo(55.5, 0.01));
      expect(voice.keys, [NavigationInstructionKey.depart]);
      device.setPosition(_beforeTurn(54.5));
      expect(voice.keys, [
        NavigationInstructionKey.depart,
        NavigationInstructionKey.turnLeft,
      ]);
      device.close();
    });
  });

  test('nothing is said off the route, and the maneuver ahead is said once '
      'back on it', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();

      // 40 m before the turn, 80 m south of the way: the turn is due, and the
      // traveller is off the route.
      device.setPosition([_beforeTurn(40)[0], -80 / metersPerDegreeMeanSphere]);
      expect(device.state.status, NavigationStatus.offRoute);
      expect(voice.keys, [NavigationInstructionKey.depart]);

      device.setPosition(_beforeTurn(40));
      expect(device.state.status, NavigationStatus.navigating);
      expect(voice.keys, [
        NavigationInstructionKey.depart,
        NavigationInstructionKey.turnLeft,
      ]);
      device.setPosition(_beforeTurn(40));
      expect(voice.said, hasLength(2));
      device.close();
    });
  });

  test('a route that lands while a position is held says nothing until that '
      'position is read on it', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        voice: voice,
      );

      device
        ..start('summit')
        ..setPosition(_beforeTurn(30));
      async.flushMicrotasks();

      expect(device.state.progress?.step, 0);
      expect(voice.keys, [
        NavigationInstructionKey.turnLeft,
      ], reason: 'read 30 m before the turn, the departure was never due');
      device.close();
    });
  });

  test('a new route hushes the voice and says its own prompts, and a stop '
      'hushes it too', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward, 'from-here': _detour}),
        voice: voice,
      );

      device.start('summit');
      async.flushMicrotasks();
      expect(voice.hushed, 1);
      expect(voice.keys, [NavigationInstructionKey.departPlain]);

      device
        ..setPosition(_north(0.01, 200))
        ..reroute('from-here');
      async.flushMicrotasks();
      expect(device.state.route?.line, _detour.line);
      expect(voice.hushed, 2);
      expect(voice.keys, [
        NavigationInstructionKey.departPlain,
        NavigationInstructionKey.departPlain,
      ], reason: 'the detour departs from where the traveller stands');

      device.stop();
      expect(device.state, NavigationState.idle);
      expect(voice.hushed, 3);
      device.setPosition([0.015, 0]);
      expect(voice.said, hasLength(2), reason: 'a stopped navigation is mute');
      device.close();
      expect(voice.hushed, 4);
    });
  });

  test('two maneuvers on one vertex are both said, in order: the first 50 m '
      'out, the second at the vertex', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({
          'summit': _cornered([
            (0, 1, rest_schema.ManeuverType.depart),
            (1, 1, rest_schema.ManeuverType.turnLeft),
            (1, 2, rest_schema.ManeuverType.turnRight),
            (2, 2, rest_schema.ManeuverType.goal),
          ]),
        }),
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();
      expect(voice.keys, [NavigationInstructionKey.departPlain]);

      device.setPosition(_beforeTurn(54.5));
      expect(voice.keys.last, NavigationInstructionKey.turnLeftPlain);
      device
        ..setPosition(_beforeTurn(20))
        ..setPosition(_beforeTurn(5.5));
      expect(voice.said, hasLength(2), reason: 'the vertex is not reached');
      device.setPosition(_beforeTurn(4.5));
      expect(voice.keys.last, NavigationInstructionKey.turnRightPlain);
      for (final position in _walk(_turning.line)) {
        device.setPosition(position);
      }

      expect(device.state.status, NavigationStatus.arrived);
      expect(voice.keys, [
        NavigationInstructionKey.departPlain,
        NavigationInstructionKey.turnLeftPlain,
        NavigationInstructionKey.turnRightPlain,
        NavigationInstructionKey.goalPlain,
      ]);
      device.close();
    });
  });

  test('of three maneuvers on one vertex, the first and the last are said, '
      'and the one between is not', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({
          'summit': _cornered([
            (0, 1, rest_schema.ManeuverType.depart),
            (1, 1, rest_schema.ManeuverType.turnLeft),
            (1, 1, rest_schema.ManeuverType.turnRight),
            (1, 2, rest_schema.ManeuverType.sharpLeft),
            (2, 2, rest_schema.ManeuverType.goal),
          ]),
        }),
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();

      device.setPosition(_beforeTurn(54.5));
      expect(voice.keys.last, NavigationInstructionKey.turnLeftPlain);
      device.setPosition(_beforeTurn(4.5));
      expect(voice.keys.last, NavigationInstructionKey.sharpLeftPlain);
      for (final position in _walk(_turning.line)) {
        device.setPosition(position);
      }

      expect(voice.keys, [
        NavigationInstructionKey.departPlain,
        NavigationInstructionKey.turnLeftPlain,
        NavigationInstructionKey.sharpLeftPlain,
        NavigationInstructionKey.goalPlain,
      ]);
      device.close();
    });
  });

  test('a route whose first step has no length says the maneuver after it as '
      'the walk begins, and no departure', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({
          'summit': _cornered([
            (0, 0, rest_schema.ManeuverType.depart),
            (0, 1, rest_schema.ManeuverType.turnLeft),
            (1, 2, rest_schema.ManeuverType.turnRight),
            (2, 2, rest_schema.ManeuverType.goal),
          ]),
        }),
        voice: voice,
      );

      device
        ..start('summit')
        ..setPosition([0, 0]);
      async.flushMicrotasks();
      expect(voice.keys, [
        NavigationInstructionKey.turnLeftPlain,
      ], reason: 'the walk begins at the start, on the first step of length');
      for (final position in _walk(_turning.line)) {
        device.setPosition(position);
      }

      expect(device.state.status, NavigationStatus.arrived);
      expect(voice.keys, [
        NavigationInstructionKey.turnLeftPlain,
        NavigationInstructionKey.turnRightPlain,
        NavigationInstructionKey.goalPlain,
      ]);
      device.close();
    });
  });

  test('a replay walked to the arrival walks the same route from its start '
      'once started again, and says its departure', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        location: ReplayLocationSource(metersPerSecond: 50),
        voice: voice,
      );
      device.start('summit');
      async
        ..flushMicrotasks()
        ..elapse(const Duration(minutes: 2));
      expect(device.state.status, NavigationStatus.arrived);
      final walked = voice.keys;

      device
        ..stop()
        ..start('summit');
      async.flushMicrotasks();

      expect(device.state.status, NavigationStatus.navigating);
      expect(device.state.progress?.along, 0);
      expect(voice.keys.skip(walked.length), [
        NavigationInstructionKey.depart,
      ], reason: 'the second walk departs from the start');
      async.elapse(const Duration(minutes: 2));
      expect(device.state.status, NavigationStatus.arrived);
      expect(voice.keys, [...walked, ...walked]);
      device.close();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a replay stopped mid-route walks the route from its start once '
      'started again, every prompt of it said', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        location: ReplayLocationSource(metersPerSecond: 50),
        voice: voice,
      );
      device.start('summit');
      async
        ..flushMicrotasks()
        // 1.5 km along, past the turn.
        ..elapse(const Duration(seconds: 30));
      expect(device.state.progress?.step, 1);
      device
        ..stop()
        ..start('summit');
      final before = voice.said.length;
      async
        ..flushMicrotasks()
        ..elapse(const Duration(minutes: 2));

      expect(voice.keys.skip(before), [
        NavigationInstructionKey.depart,
        NavigationInstructionKey.turnLeft,
        NavigationInstructionKey.goalPlain,
      ]);
      device.close();
    });
  });

  test('a replay walks each route followed to its arrival, with no device '
      'location', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward}),
        location: ReplayLocationSource(metersPerSecond: 50),
        voice: voice,
      );

      device.start('summit');
      async.flushMicrotasks();
      expect(device.state.status, NavigationStatus.navigating);
      async.elapse(const Duration(minutes: 1));

      expect(device.state.status, NavigationStatus.arrived);
      expect(device.state.progress?.toArrival.distance, 0);
      expect(voice.keys, [
        NavigationInstructionKey.departPlain,
        NavigationInstructionKey.goalPlain,
      ]);
      device.close();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('after a close every command does nothing, and the source states to '
      'nobody', () {
    fakeAsync((async) {
      final location = _ScriptedLocation();
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _eastward}),
        location: location,
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();
      device.close();
      final state = device.state;
      final hushed = voice.hushed;

      device
        ..start('summit')
        ..setPosition([double.nan, 0])
        ..setPosition([0.02, 0])
        ..reroute('summit')
        ..stop()
        ..close();
      async.flushMicrotasks();

      expect(device.state, state);
      expect(location.started, 1);
      expect(location.stopped, 1);
      expect(location.state([0.02, 0]), isFalse);
      expect(voice.hushed, hushed);
      var done = false;
      final afterClose = <NavigationState>[];
      final listening = device.subscribe().listen(
        afterClose.add,
        onDone: () => done = true,
      );
      async.flushMicrotasks();
      expect(afterClose, [state]);
      expect(done, isTrue);
      unawaited(listening.cancel());
    });
  });

  test('a position that names no place is refused by its value, and moves '
      'nothing', () {
    fakeAsync((async) {
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
        voice: voice,
      );
      device.start('summit');
      async.flushMicrotasks();
      final before = device.state;

      expect(
        () => device.setPosition([double.nan, 45.92]),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            [isNaN, 45.92],
          ),
        ),
      );
      expect(device.state, before);
      expect(voice.said, hasLength(1));
      device.close();
    });
  });

  test('a route that fails says nothing, and the source follows none', () {
    fakeAsync((async) {
      final location = _ScriptedLocation();
      final voice = _RecordingVoice();
      final device = DeviceNavigationEngine<String>(
        route: _source(const {}),
        location: location,
        voice: voice,
      );

      device.start('nowhere');
      async.flushMicrotasks();

      expect(device.state.status, NavigationStatus.failed);
      expect(device.state.error, isA<RouteFailedNavigationError>());
      expect(location.followed, isEmpty);
      expect(voice.said, isEmpty);
      device.close();
    });
  });

  test('its defaults locate nothing and say nothing', () {
    fakeAsync((async) {
      final device = DeviceNavigationEngine<String>(
        route: _source({'summit': _turning}),
      );
      device.start('summit');
      async.elapse(const Duration(minutes: 1));
      expect(device.state.status, NavigationStatus.navigating);
      expect(device.state.progress, isNull);
      device.setPosition(_beforeTurn(10));
      expect(device.state.progress?.step, 0);
      device.close();
    });
  });
}
