import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// CONTRACT-GAPS, `geo.navigation.stepless-route`: a route whose steps do not
/// tile its line, built by a caller rather than read by an adapter, and the
/// departure's length over a vertex that names no place.
void main() {
  const line = [
    [0.0, 0.0],
    [0.01, 0.0],
    [0.02, 0.0],
  ];

  test('steps that do not tile the line are refused, and the route departs '
      'and arrives', () {
    final followed = followedRouteOf(
      const NavigationRoute(
        line: line,
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 1,
            maneuver: rest_schema.ManeuverType.depart,
            name: 'Chemin des Praz',
          ),
        ],
        duration: 600,
      ),
    );

    expect(followed?.steps, [
      NavigationStep(
        fromIndex: 0,
        toIndex: 2,
        maneuver: rest_schema.ManeuverType.depart,
        distance: routeLengthMeters(line),
        duration: 600,
      ),
      const NavigationStep(
        fromIndex: 2,
        toIndex: 2,
        maneuver: rest_schema.ManeuverType.goal,
        distance: 0,
        duration: 0,
      ),
    ]);
  });

  test('the departure\'s length bridges a vertex that names no place', () {
    final followed = followedRouteOf(
      const NavigationRoute(
        line: [
          [0, 0],
          [double.nan, 0],
          [0.02, 0],
        ],
      ),
    );

    expect(
      followed?.steps.first.distance,
      closeTo(
        routeLengthMeters(const [
          [0, 0],
          [0.02, 0],
        ]),
        1e-9,
      ),
    );
    expect(followed?.steps.first.toIndex, 2);
  });

  test('steps that tile the line are followed as they are, the same list', () {
    const steps = [
      NavigationStep(
        fromIndex: 0,
        toIndex: 2,
        maneuver: rest_schema.ManeuverType.depart,
      ),
      NavigationStep(
        fromIndex: 2,
        toIndex: 2,
        maneuver: rest_schema.ManeuverType.goal,
      ),
    ];
    final followed = followedRouteOf(
      const NavigationRoute(line: line, steps: steps),
    );

    expect(identical(followed?.steps, steps), isTrue);
    expect(identical(followed?.line, line), isTrue);
  });

  test('two routes followed over the same line and steps are equal', () {
    final a = followedRouteOf(const NavigationRoute(line: line));
    final b = followedRouteOf(
      const NavigationRoute(
        line: [
          [0, 0],
          [0.01, 0],
          [0.02, 0],
        ],
      ),
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a == followedRouteOf(const NavigationRoute(line: line, duration: 1)),
      isFalse,
    );
  });
}
