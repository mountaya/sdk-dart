import 'package:mountaya_client/mountaya_client.dart' show GeoJsonLineString;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/navigation/rules/navigation_progress_at.dart'
    show navigationReadingAt;
import 'package:test/test.dart';

/// Four stretches, east then north, followed by two steps and an arrival.
final FollowedRoute _route = _followed(
  const NavigationRoute(
    line: [
      [0, 0],
      [0.01, 0],
      [0.02, 0],
      [0.02, 0.01],
      [0.02, 0.02],
    ],
    steps: [
      NavigationStep(
        fromIndex: 0,
        toIndex: 2,
        maneuver: rest_schema.ManeuverType.depart,
        duration: 1200,
      ),
      NavigationStep(
        fromIndex: 2,
        toIndex: 4,
        maneuver: rest_schema.ManeuverType.turnLeft,
        duration: 900,
      ),
      NavigationStep(
        fromIndex: 4,
        toIndex: 4,
        maneuver: rest_schema.ManeuverType.goal,
        duration: 0,
      ),
    ],
  ),
);

final double _length = routeLengthMeters(_route.line);

FollowedRoute _followed(NavigationRoute route) =>
    followedRouteOf(route) ?? fail('the route holds no vertex');

/// CONTRACT-GAPS, `geo.navigation.progress`: the edges the fixture does not
/// state.
void main() {
  test('a previous that is no number reads as 0', () {
    expect(navigationProgressAt(_route, [0, 0], previous: double.nan).along, 0);
  });

  test('a previous is held within the route\'s length', () {
    expect(navigationProgressAt(_route, [0, 0], previous: -500).along, 0);
    final past = navigationProgressAt(_route, [0, 0], previous: 1e9);
    expect(past.along, _length);
    expect(past.toArrival.distance, 0);
    expect(past.step, 1);
  });

  test('a position that names no place reads no number, in the step holding '
      'the first stretch ahead of previous', () {
    for (final position in [
      [double.nan, 0.0],
      [0.0, double.infinity],
      [0.0],
      <double>[],
    ]) {
      final progress = navigationProgressAt(_route, position, previous: 3000);
      expect(progress.along, isNaN, reason: '$position');
      expect(progress.toManeuver.distance, isNaN, reason: '$position');
      expect(progress.toArrival.distance, isNaN, reason: '$position');
      expect(progress.toManeuver.duration, isNaN, reason: '$position');
      expect(progress.step, 1, reason: '$position');
      expect(progress.next, 2, reason: '$position');
    }
  });

  test('a vertex that names no place is bridged', () {
    final bridged = _followed(
      const NavigationRoute(
        line: [
          [0, 0],
          [0.01, double.nan],
          [0.02, 0],
        ],
      ),
    );
    final progress = navigationProgressAt(bridged, [0.01, 0], previous: 0);

    final whole = routeLengthMeters(const [
      [0, 0],
      [0.02, 0],
    ]);
    expect(progress.along, closeTo(whole / 2, 1e-6));
    expect(progress.toArrival.distance, closeTo(whole / 2, 1e-6));
    expect(progress.step, 0);
  });

  test('a foot on a stretch\'s far end stands exactly at that vertex', () {
    final progress = navigationProgressAt(_route, [0.02, 0], previous: 0);

    expect(progress.along, cumulativeMeters(_route.line)[2]);
    expect(progress.toManeuver.distance, 0);
    expect(progress.toManeuver.duration, 0);
    expect(progress.step, 0);
  });

  test('the later durations are added in travel order, and none where one '
      'states none', () {
    final stated = _followed(
      const NavigationRoute(
        line: [
          [0, 0],
          [0.01, 0],
          [0.02, 0],
        ],
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 1,
            maneuver: rest_schema.ManeuverType.depart,
            duration: 0.1,
          ),
          NavigationStep(
            fromIndex: 1,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.continue_,
            duration: 0.2,
          ),
          NavigationStep(
            fromIndex: 2,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.goal,
            duration: 0.3,
          ),
        ],
      ),
    );
    expect(
      navigationProgressAt(stated, [0, 0], previous: 0).toArrival.duration,
      (0.1 + 0.2) + 0.3,
    );

    final unstated = _followed(
      NavigationRoute(
        line: stated.line,
        steps: [
          stated.steps[0],
          const NavigationStep(
            fromIndex: 1,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.continue_,
          ),
          stated.steps[2],
        ],
      ),
    );
    final progress = navigationProgressAt(unstated, [0, 0], previous: 0);
    expect(progress.toManeuver.duration, 0.1);
    expect(progress.toArrival.duration, isNull);
  });

  test('a far-off position pushes progress ahead for good', () {
    final far = navigationProgressAt(_route, [0.03, 0.019], previous: 0);
    expect(far.along, greaterThan(_length * 0.9));

    final back = navigationProgressAt(_route, [0.005, 0], previous: far.along);
    expect(back.along, far.along);
  });

  test(
    'one pass reads the progress and the distance to the route each rule '
    'reads alone, on a loop, an out-and-back, a gap and the antimeridian',
    () {
      final routes = <FollowedRoute>[
        _route,
        // A loop, back where it began.
        _followed(
          const NavigationRoute(
            line: [
              [0, 0],
              [0.01, 0],
              [0.01, 0.01],
              [0, 0.01],
              [0, 0],
            ],
          ),
        ),
        // An out-and-back, the way back a hair beside the way out.
        _followed(
          const NavigationRoute(
            line: [
              [0, 0],
              [0.01, 0],
              [0.02, 0],
              [0.01, 0.00001],
              [0, 0.00001],
            ],
          ),
        ),
        // Two vertices that name no place, bridged.
        _followed(
          const NavigationRoute(
            line: [
              [0, 0],
              [double.nan, 0],
              [0.01, 0],
              [0.02],
              [0.02, 0.01],
            ],
          ),
        ),
        // Across the antimeridian.
        _followed(
          const NavigationRoute(
            line: [
              [179.99, 0],
              [-179.99, 0],
              [-179.98, 0.01],
            ],
          ),
        ),
        // One vertex, no stretch.
        _followed(
          const NavigationRoute(
            line: [
              [0, 0],
            ],
          ),
        ),
      ];
      var readings = 0;
      for (final route in routes) {
        final total = cumulativeMeters(route.line).last;
        final positions = <List<double>>[
          for (final vertex in route.line)
            if (vertex.length > 1 && vertex[0].isFinite)
              for (final (east, north) in const [
                (0.0, 0.0),
                (0.0004, 0.0003),
                (-0.002, 0.001),
                (0.03, -0.02),
              ])
                [vertex[0] + east, vertex[1] + north],
          const [180, 0],
          const [-180, 0.005],
          const [double.nan, 0],
          const [0],
        ];
        for (final position in positions) {
          for (final previous in [
            0.0,
            total / 3,
            total * 2 / 3,
            total,
            double.nan,
            -5.0,
            1e9,
          ]) {
            final reading = navigationReadingAt(
              route,
              position,
              previous: previous,
            );
            final reason = '$position from $previous on ${route.line}';
            expect(
              reading.progress,
              navigationProgressAt(route, position, previous: previous),
              reason: reason,
            );
            expect(
              reading.metersToRoute,
              metersToRoute(position, [GeoJsonLineString(route.line)]),
              reason: reason,
            );
            readings += 1;
          }
        }
      }
      expect(readings, greaterThan(500));
    },
  );
}
