import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/engines/measure_probe.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

/// 2 km east along the equator.
const List<List<double>> _eastward = [
  [0, 0],
  [0.018, 0],
];

/// The measurements a walk of a route may cost, over every tick: one, as the route is followed.
///
/// A measurement is a haversine per vertex of the whole route, and a replay states a position at
/// every tick, so a line measured per tick pays for its whole length again at every tick.
const int replayMeasureBudget = 1;

/// A route of [vertices] vertices zigzagging east from the equator, about 11 m a stretch, with a
/// vertex that names no place every hundredth and an altitude on every tenth: the vertices a long
/// route's geometry holds.
List<List<double>> _zigzag(int vertices) => [
  for (var vertex = 0; vertex < vertices; vertex += 1)
    if (vertex % 100 == 50)
      [double.nan, 0]
    else if (vertex % 10 == 0)
      [vertex * 0.0001, (vertex % 3) * 0.00002, 1200 + vertex * 0.1]
    else
      [vertex * 0.0001, (vertex % 3) * 0.00002],
];

FollowedRoute _followed(List<List<double>> line) =>
    switch (followedRouteOf(NavigationRoute(line: line))) {
      final followed? => followed,
      null => throw StateError('no route to follow: $line'),
    };

void main() {
  test('a route is walked from its start at the speed given, one position '
      'each interval', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 500);
      final stated = <List<double>>[];

      source
        ..start(stated.add)
        ..follow(_followed(_eastward));
      expect(stated, [
        [0.0, 0.0],
      ], reason: 'the start is stated as the route is followed');
      async.elapse(const Duration(seconds: 2));
      source.stop();

      expect(stated, hasLength(3));
      expect(haversineMeters([0, 0], stated[1]), closeTo(500, 1e-6));
      expect(haversineMeters([0, 0], stated[2]), closeTo(1000, 1e-6));
      expect(routeLengthMeters(_eastward), greaterThan(1000));
    });
  });

  test('a walk ends on the route\'s last position, stated once', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(
        metersPerSecond: 900,
        interval: const Duration(milliseconds: 500),
      );
      final stated = <List<double>>[];

      source
        ..start(stated.add)
        ..follow(_followed(_eastward));
      async.elapse(const Duration(minutes: 1));

      // 2 km at 450 m a step is five steps, the last one short, and the start
      // before them.
      expect(stated, hasLength(6));
      expect(stated.last, [0.018, 0.0]);
      expect(
        stated.map((position) => position[0]).toSet(),
        hasLength(6),
        reason: 'no position is stated twice',
      );
      expect(async.pendingTimers, isEmpty);
      source.stop();
    });
  });

  test('the time walked is read from the clock, so a late tick still stands '
      'where the speed puts it', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 100);
      final stated = <List<double>>[];
      source
        ..start(stated.add)
        ..follow(_followed(_eastward));
      async.elapse(Duration.zero);

      // The tick due at 1 s comes at 1.5 s, as on a device that was busy: it
      // states where 1.5 s of walking leads.
      async
        ..elapseBlocking(const Duration(milliseconds: 1500))
        ..elapse(Duration.zero);
      expect(stated, hasLength(2));
      expect(haversineMeters([0, 0], stated.last), closeTo(150, 1e-6));
      source.stop();
    });
  });

  test('the start is stated before the follow returns, so what it brings '
      'about comes first', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 100);
      final heard = <String>[];
      source.start((position) => heard.add('stated $position'));

      source.follow(_followed(_eastward));
      heard.add('followed');

      expect(heard, ['stated [0.0, 0.0]', 'followed']);
      source.stop();
    });
  });

  test('a stop or a new route the start brings about ends the walk it '
      'began', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 100);
      final stated = <List<double>>[];
      var stopping = true;
      source
        ..start((position) {
          stated.add(position);
          if (stopping) {
            stopping = false;
            source.stop();
          }
        })
        ..follow(_followed(_eastward));
      async.elapse(const Duration(seconds: 5));
      expect(stated, [
        [0.0, 0.0],
      ]);
      expect(async.pendingTimers, isEmpty);

      final other = _followed(const [
        [1, 1],
        [1.01, 1],
      ]);
      final redirected = ReplayLocationSource(metersPerSecond: 100);
      var redirecting = true;
      final walked = <List<double>>[];
      redirected
        ..start((position) {
          walked.add(position);
          if (redirecting) {
            redirecting = false;
            redirected.follow(other);
          }
        })
        ..follow(_followed(_eastward));
      async.elapse(const Duration(seconds: 2));
      expect(walked.take(2), [
        [0.0, 0.0],
        [1.0, 1.0],
      ]);
      expect(walked, hasLength(4));
      expect(
        walked.skip(2).every((position) => position[0] > 1),
        isTrue,
        reason: 'the new route is walked, and the first one no further',
      );
      expect(async.pendingTimers, hasLength(1), reason: 'one walk goes on');
      redirected.stop();
    });
  });

  test('a clock read back in time moves the traveller nowhere, and the walk '
      'goes on once it is read ahead again', () {
    fakeAsync((async) {
      var now = DateTime.utc(2026, 11, 22, 8);
      withClock(Clock(() => now), () {
        final source = ReplayLocationSource(metersPerSecond: 100);
        final stated = <List<double>>[];
        source
          ..start(stated.add)
          ..follow(_followed(_eastward));

        now = now.add(const Duration(seconds: 2));
        async.elapse(const Duration(seconds: 1));
        now = now.subtract(const Duration(seconds: 5));
        async.elapse(const Duration(seconds: 1));
        now = now.add(const Duration(seconds: 7));
        async.elapse(const Duration(seconds: 1));
        source.stop();

        expect(
          [
            for (final position in stated) haversineMeters([0, 0], position),
          ],
          [0, closeTo(200, 1e-6), closeTo(200, 1e-6), closeTo(400, 1e-6)],
        );
      });
    });
  });

  test('outside a zone that sets a clock, the walk is paced on the device\'s '
      'own clock', () async {
    final source = ReplayLocationSource(
      metersPerSecond: 1000,
      interval: const Duration(milliseconds: 5),
    );
    final stated = <List<double>>[];
    source
      ..start(stated.add)
      ..follow(_followed(_eastward));
    // Real time, however busy the machine: a few ticks at the least, two seconds at the most.
    for (var waits = 0; stated.length < 4 && waits < 400; waits += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    source.stop();

    final walked = [
      for (final position in stated) haversineMeters([0, 0], position),
    ];
    expect(walked.length, greaterThan(2));
    for (var index = 1; index < walked.length; index += 1) {
      expect(walked[index], greaterThanOrEqualTo(walked[index - 1]));
    }
    expect(walked.last, greaterThan(0));
  });

  test('a new route is walked from its own start, and none ends the walk', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 10);
      final stated = <List<double>>[];
      source.start(stated.add);

      source.follow(_followed(_eastward));
      async.elapse(Duration.zero);
      expect(stated.last, [0.0, 0.0]);
      async.elapse(const Duration(seconds: 3));
      source.follow(
        _followed(const [
          [1, 1],
          [1.01, 1],
        ]),
      );
      async.elapse(Duration.zero);
      expect(stated.last, [1.0, 1.0]);

      source.follow(null);
      final count = stated.length;
      async.elapse(const Duration(minutes: 1));
      expect(stated, hasLength(count));
      expect(async.pendingTimers, isEmpty);
      source.stop();
    });
  });

  test('a speed that is no number above zero stands at the route\'s '
      'start', () {
    for (final speed in [0.0, -3.0, double.nan, double.infinity]) {
      fakeAsync((async) {
        final source = ReplayLocationSource(metersPerSecond: speed);
        final stated = <List<double>>[];
        source
          ..start(stated.add)
          ..follow(_followed(_eastward));
        async.elapse(const Duration(seconds: 10));
        source.stop();

        expect(stated, [
          [0.0, 0.0],
        ], reason: 'at $speed m/s');
        expect(async.pendingTimers, isEmpty);
      });
    }
  });

  test('nothing is stated before a start or after a stop', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 10);
      final stated = <List<double>>[];
      source.follow(_followed(_eastward));
      async.elapse(const Duration(seconds: 5));
      expect(stated, isEmpty);

      source.start(stated.add);
      expect(stated, [
        [0.0, 0.0],
      ], reason: 'the start of the route followed is stated as it starts');
      async.elapse(const Duration(seconds: 3));
      source
        ..start(stated.add)
        ..stop();
      final count = stated.length;
      async.elapse(const Duration(seconds: 5));

      expect(count, 4);
      expect(stated, hasLength(count));
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a position the navigation refuses ends the walk', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 10);
      var tries = 0;
      source
        ..start((position) {
          tries += 1;
          throw ArgumentError.value(position, 'position', 'refused');
        })
        ..follow(_followed(_eastward));
      async.elapse(const Duration(seconds: 10));
      source.stop();

      expect(tries, 1);
    });
  });

  test('each position is the one positionAtMeters places on the line, to '
      'the last digit, a vertex that names none and a leg across the '
      'antimeridian among them', () {
    const List<List<double>> line = [
      [179.98, -0.01, 1500],
      [double.nan, 0],
      [179.995, 0.0],
      [1],
      [-179.99, 0.01],
      [-179.97, 0.012],
    ];
    fakeAsync((async) {
      final source = ReplayLocationSource(
        metersPerSecond: 37,
        interval: const Duration(milliseconds: 250),
      );
      final stated = <List<double>>[];
      source
        ..start(stated.add)
        ..follow(_followed(line));
      async.elapse(const Duration(minutes: 5));
      source.stop();

      // The time walked at each tick as the source reads it, in whole microseconds, and the
      // distance it puts the traveller at, held within the line's length.
      final length = routeLengthMeters(line);
      final expected = [
        for (var tick = 0; tick < stated.length; tick += 1)
          positionAtMeters(
            line,
            math.min(
              length,
              37 * (tick * 250000 / Duration.microsecondsPerSecond),
            ),
          ),
      ];
      expect(stated, hasLength(greaterThan(20)));
      expect(stated, expected);
      expect(stated.last, positionAtMeters(line, length));
    });
  });

  group('hot-path budgets', () {
    test('hot-path budget replay-measure: a route of 2,000 vertices walked '
        'sixty ticks is measured at most replayMeasureBudget times, as it is '
        'followed, and never at a tick', () {
      final line = _zigzag(2000);
      final stated = <List<double>>[];
      // Every line measured while the route is followed and walked, each the very list it was.
      final probe = MeasureProbe();
      fakeAsync((async) {
        final source = ReplayLocationSource(metersPerSecond: 50);
        probe.inside(() {
          source
            ..start(stated.add)
            ..follow(_followed(line));
        });
        async.elapse(const Duration(seconds: 60));
        source.stop();
      });

      // The walk ran: the start, then a position at each of the sixty ticks, each farther along.
      expect(stated, hasLength(61));
      final along = [
        for (final position in stated) haversineMeters(line.first, position),
      ];
      for (var tick = 1; tick < along.length; tick += 1) {
        expect(along[tick], greaterThan(along[tick - 1]));
      }
      expect(stated.last, positionAtMeters(line, 50.0 * 60));

      // The route's line was measured once, as it was followed: the count is the budget, and the
      // proof the route was measured at all. No tick measured anything.
      expect(
        probe.lines.where((measured) => identical(measured, line)),
        hasLength(replayMeasureBudget),
      );
      expect(probe.lines, hasLength(replayMeasureBudget));
    });
  });

  test('a line whose vertices name no place is not walked', () {
    fakeAsync((async) {
      final source = ReplayLocationSource(metersPerSecond: 10);
      final stated = <List<double>>[];
      source
        ..start((position) {
          if (position.any((number) => number.isNaN)) {
            throw ArgumentError.value(position, 'position', 'names no place');
          }
          stated.add(position);
        })
        ..follow(
          _followed(const [
            [double.nan, 0],
            [1],
          ]),
        );
      async.elapse(const Duration(seconds: 10));

      expect(stated, isEmpty);
      expect(async.pendingTimers, isEmpty);
      source.stop();
    });
  });
}
