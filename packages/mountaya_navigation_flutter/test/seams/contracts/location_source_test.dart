import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart' show AbortSignal;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

/// A source that reads the device, as an app writes one: it takes the default [follow].
final class _PlatformSource extends LocationSource {
  final List<String> asked = [];

  @override
  void start(void Function(List<double> position) deliver) =>
      asked.add('start');

  @override
  void stop() => asked.add('stop');
}

FollowedRoute _followed(NavigationRoute route) =>
    switch (followedRouteOf(route)) {
      final followed? => followed,
      null => throw StateError('no route to follow: $route'),
    };

void main() {
  test('a source that reads the device is told of a route and does nothing '
      'with it', () {
    final source = _PlatformSource();
    final route = _followed(
      const NavigationRoute(
        line: [
          [0, 0],
          [0.01, 0],
        ],
      ),
    );

    source
      ..follow(route)
      ..follow(null);

    expect(source.asked, isEmpty);
  });

  group('over a stream', () {
    test(
      'states each position the stream emits from a start to a stop',
      () async {
        final positions = StreamController<List<double>>.broadcast();
        final source = LocationSource.fromStream(positions.stream);
        final stated = <List<double>>[];

        positions.add([0, 0]);
        source.start(stated.add);
        positions
          ..add([1, 1])
          ..add([2, 2]);
        await pumpEventQueue();
        source.stop();
        positions.add([3, 3]);
        await pumpEventQueue();

        expect(stated, [
          [1, 1],
          [2, 2],
        ]);
        expect(positions.hasListener, isFalse, reason: 'the stop cancels it');
        await positions.close();
      },
    );

    test('listens once however often it is started, and again after a '
        'stop', () async {
      var listens = 0;
      final positions = StreamController<List<double>>.broadcast(
        onListen: () => listens += 1,
      );
      final source = LocationSource.fromStream(positions.stream);
      final stated = <List<double>>[];

      source
        ..start(stated.add)
        ..start(stated.add);
      expect(listens, 1);
      source
        ..stop()
        ..stop()
        ..start(stated.add);
      positions.add([4, 4]);
      await pumpEventQueue();

      expect(listens, 2);
      expect(stated, [
        [4, 4],
      ]);
      source.stop();
      await positions.close();
    });

    test('a position the engine refuses is thrown back to the source, which '
        'leaves it to the zone', () async {
      final positions = StreamController<List<double>>();
      final engine = DeviceNavigationEngine<String>(
        route: (String request, AbortSignal signal) async =>
            const NavigationRoute(
              line: [
                [0, 0],
                [0.01, 0],
              ],
            ),
        location: LocationSource.fromStream(positions.stream),
      );
      final uncaught = <Object>[];

      await runZonedGuarded(() async {
        engine.start('summit');
        await pumpEventQueue();
        positions
          ..add([double.nan, 0])
          ..add([0.005, 0]);
        await pumpEventQueue();
      }, (error, stackTrace) => uncaught.add(error));

      expect(uncaught, [isA<ArgumentError>()]);
      expect(
        engine.state.progress?.along,
        greaterThan(0),
        reason: 'the next position is read',
      );
      engine.close();
      await positions.close();
    });

    test('a position the engine refuses and an error on the stream are told '
        'to onError, and the next position is read', () async {
      final positions = StreamController<List<double>>();
      final errors = <Object>[];
      final engine = DeviceNavigationEngine<String>(
        route: (String request, AbortSignal signal) async =>
            const NavigationRoute(
              line: [
                [0, 0],
                [0.01, 0],
              ],
            ),
        location: LocationSource.fromStream(
          positions.stream,
          onError: errors.add,
        ),
      );
      final uncaught = <Object>[];

      await runZonedGuarded(() async {
        engine.start('summit');
        await pumpEventQueue();
        positions
          ..add([double.nan, 0])
          ..addError(StateError('the stack lost the satellites'))
          ..add([0.005, 0]);
        await pumpEventQueue();
      }, (error, stackTrace) => uncaught.add(error));

      expect(errors, [isA<ArgumentError>(), isA<StateError>()]);
      expect(uncaught, isEmpty);
      expect(
        engine.state.progress?.along,
        greaterThan(0),
        reason: 'the next position is read',
      );
      engine.close();
      await positions.close();
    });

    test('an error on the stream with no onError reaches the zone, and the '
        'next position is read', () async {
      final positions = StreamController<List<double>>.broadcast();
      final source = LocationSource.fromStream(positions.stream);
      final stated = <List<double>>[];
      final uncaught = <Object>[];

      await runZonedGuarded(() async {
        source.start(stated.add);
        positions
          ..addError(StateError('the stack lost the satellites'))
          ..add([1, 1]);
        await pumpEventQueue();
      }, (error, stackTrace) => uncaught.add(error));

      expect(uncaught, [isA<StateError>()]);
      expect(stated, [
        [1, 1],
      ]);
      source.stop();
      await positions.close();
    });
  });
}
