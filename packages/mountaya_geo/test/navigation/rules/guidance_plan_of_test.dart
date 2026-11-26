import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

FollowedRoute _followed(NavigationRoute route) =>
    switch (followedRouteOf(route)) {
      final followed? => followed,
      null => throw StateError('no route to follow: $route'),
    };

GuidancePlan _plan(NavigationRoute route) =>
    switch (guidancePlanOf(_followed(route))) {
      final plan? => plan,
      null => throw StateError('no plan for $route'),
    };

/// A step over [from] to [to] asking for [maneuver], on a way of no name.
NavigationStep _step(int from, int to, rest_schema.ManeuverType maneuver) =>
    NavigationStep(fromIndex: from, toIndex: to, maneuver: maneuver);

/// Each step's prompts, as the key, the trigger and the id of each.
List<List<(NavigationInstructionKey, double, int)>> _prompts(
  GuidancePlan plan,
) => [
  for (final step in plan.steps)
    [
      for (final prompt in step.prompts)
        (prompt.instruction.key, prompt.meters, prompt.id),
    ],
];

/// East from the equator's origin to 0.01° and north from there to 0.01°, about 1.1 km each.
const List<List<double>> _corner = [
  [0.0, 0.0],
  [0.01, 0.0],
  [0.01, 0.01],
];

void main() {
  test('a route with no steps departs over its whole line, then announces '
      'the arrival', () {
    const line = [
      [0.0, 0.0],
      [0.01, 0.0],
      [0.02, 0.0],
    ];
    final length = routeLengthMeters(line);
    final plan = _plan(const NavigationRoute(line: line, duration: 1200));

    expect(plan.steps, hasLength(2));
    expect(plan.steps[0].meters, length);
    expect(plan.steps[0].instruction.key, NavigationInstructionKey.departPlain);
    expect(plan.steps[0].prompts.map((prompt) => prompt.id), [0, 1]);
    expect(plan.steps[0].prompts.map((prompt) => prompt.instruction.key), [
      NavigationInstructionKey.departPlain,
      NavigationInstructionKey.goalPlain,
    ]);
    expect(plan.steps[0].prompts.map((prompt) => prompt.meters), [
      length,
      promptMeters,
    ]);
    expect(plan.steps[1].meters, 0, reason: 'a step of one place is no length');
    expect(
      plan.steps[1].prompts,
      isEmpty,
      reason: 'the last step leads to no maneuver',
    );
  });

  test('each step announces the maneuver that ends it, the farthest prompt '
      'first', () {
    const line = [
      [0.0, 0.0],
      [0.0002, 0.0],
      [0.0002, 0.005],
      [0.0002, 0.01],
    ];
    final plan = _plan(
      const NavigationRoute(
        line: line,
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 1,
            maneuver: rest_schema.ManeuverType.depart,
            name: 'Chemin',
          ),
          NavigationStep(
            fromIndex: 1,
            toIndex: 3,
            maneuver: rest_schema.ManeuverType.turnLeft,
            name: 'Sentier',
            duration: 300,
          ),
          NavigationStep(
            fromIndex: 3,
            toIndex: 3,
            maneuver: rest_schema.ManeuverType.goal,
          ),
        ],
      ),
    );
    final measured = cumulativeMeters(line);

    expect(plan.steps.map((step) => step.meters), [
      measured[1],
      measured[3] - measured[1],
      0,
    ]);
    expect(plan.steps.map((step) => step.instruction.key), [
      NavigationInstructionKey.depart,
      NavigationInstructionKey.turnLeft,
      NavigationInstructionKey.goalPlain,
    ]);
    // The first step is 22 m, shorter than the prompt's lead: the turn is said
    // as it begins.
    expect(measured[1], lessThan(promptMeters));
    expect(plan.steps[0].prompts.map((prompt) => prompt.meters), [
      measured[1],
      measured[1],
    ]);
    expect(plan.steps[0].prompts.map((prompt) => prompt.instruction.name), [
      'Chemin',
      'Sentier',
    ]);
    expect(plan.steps[1].prompts.map((prompt) => prompt.meters), [
      promptMeters,
    ]);
    expect(plan.steps[1].prompts.map((prompt) => prompt.instruction.key), [
      NavigationInstructionKey.goalPlain,
    ]);
    expect(
      plan.steps.expand((step) => step.prompts).map((prompt) => prompt.id),
      [0, 1, 2],
    );
  });

  test('a vertex that names no place is left out, and the length bridges '
      'it', () {
    final plan = _plan(
      const NavigationRoute(
        line: [
          [0, 0, 120],
          [double.nan, 0],
          [0.01, 0, 150],
        ],
      ),
    );

    expect(
      plan.steps[0].meters,
      haversineMeters([0, 0], [0.01, 0]),
      reason: 'an altitude is not read',
    );
  });

  test('a step whose vertices name no place is no length', () {
    final plan = _plan(
      const NavigationRoute(
        line: [
          [0, 0],
          [double.nan, double.nan],
          [double.nan, double.nan],
          [0.01, 0],
        ],
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 1,
            maneuver: rest_schema.ManeuverType.depart,
          ),
          NavigationStep(
            fromIndex: 1,
            toIndex: 2,
            maneuver: rest_schema.ManeuverType.continue_,
          ),
          NavigationStep(
            fromIndex: 2,
            toIndex: 3,
            maneuver: rest_schema.ManeuverType.turnRight,
          ),
          NavigationStep(
            fromIndex: 3,
            toIndex: 3,
            maneuver: rest_schema.ManeuverType.goal,
          ),
        ],
      ),
    );

    expect(plan.steps.map((step) => step.meters), [
      0,
      0,
      haversineMeters([0, 0], [0.01, 0]),
      0,
    ]);
  });

  test('a route of one vertex is no length, and one whose vertices name no '
      'place has no plan', () {
    final single = _plan(
      const NavigationRoute(
        line: [
          [6.8652, 45.9237],
        ],
      ),
    );
    expect(single.steps, hasLength(2));
    expect(single.steps.every((step) => step.meters == 0), isTrue);

    final placeless = _followed(
      const NavigationRoute(
        line: [
          [double.nan, 1],
          [2],
        ],
      ),
    );
    expect(guidancePlanOf(placeless), isNull);
  });

  test('each step\'s length is read from the lengths the followed route was '
      'measured with, never measured again', () {
    final route = _followed(
      const NavigationRoute(
        line: [
          [6.8652, 45.9237],
          [6.8752, 45.9287],
          [double.nan, 45.95],
          [6.9271, 45.9682],
          [6.9301, 45.9702],
        ],
        steps: [
          NavigationStep(
            fromIndex: 0,
            toIndex: 3,
            maneuver: rest_schema.ManeuverType.depart,
          ),
          NavigationStep(
            fromIndex: 3,
            toIndex: 4,
            maneuver: rest_schema.ManeuverType.turnRight,
          ),
          NavigationStep(
            fromIndex: 4,
            toIndex: 4,
            maneuver: rest_schema.ManeuverType.goal,
          ),
        ],
      ),
    );
    final plan = guidancePlanOf(route);

    expect(plan?.steps.map((step) => step.meters), [
      for (final step in route.steps)
        route.measured[step.toIndex] - route.measured[step.fromIndex],
    ]);
    expect(route.measured, cumulativeMeters(route.line));
  });

  test('the prompt\'s lead is fifty meters', () {
    expect(promptMeters, 50);
  });

  group('a step of no length', () {
    test('after a step of length moves its prompt to that step, due at the '
        'vertex the maneuvers share', () {
      final measured = cumulativeMeters(_corner);
      final plan = _plan(
        NavigationRoute(
          line: _corner,
          steps: [
            _step(0, 1, rest_schema.ManeuverType.depart),
            _step(1, 1, rest_schema.ManeuverType.turnLeft),
            _step(1, 2, rest_schema.ManeuverType.turnRight),
            _step(2, 2, rest_schema.ManeuverType.goal),
          ],
        ),
      );

      expect(plan.steps.map((step) => step.meters), [
        measured[1],
        0,
        measured[2] - measured[1],
        0,
      ]);
      expect(_prompts(plan), [
        [
          (NavigationInstructionKey.departPlain, measured[1], 0),
          (NavigationInstructionKey.turnLeftPlain, promptMeters, 1),
          (NavigationInstructionKey.turnRightPlain, 0.0, 2),
        ],
        <(NavigationInstructionKey, double, int)>[],
        [(NavigationInstructionKey.goalPlain, promptMeters, 3)],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });

    test('of two vertices on one place has no length, and moves as a step of '
        'one vertex does', () {
      final plan = _plan(
        const NavigationRoute(
          line: [
            [0.0, 0.0],
            [0.01, 0.0],
            [0.01, 0.0],
            [0.01, 0.01],
          ],
          steps: [
            NavigationStep(
              fromIndex: 0,
              toIndex: 1,
              maneuver: rest_schema.ManeuverType.depart,
            ),
            NavigationStep(
              fromIndex: 1,
              toIndex: 2,
              maneuver: rest_schema.ManeuverType.turnLeft,
            ),
            NavigationStep(
              fromIndex: 2,
              toIndex: 3,
              maneuver: rest_schema.ManeuverType.turnRight,
            ),
            NavigationStep(
              fromIndex: 3,
              toIndex: 3,
              maneuver: rest_schema.ManeuverType.goal,
            ),
          ],
        ),
      );

      expect(plan.steps[1].meters, 0);
      expect(plan.steps[1].prompts, isEmpty);
      expect(plan.steps[0].prompts.map((prompt) => prompt.instruction.key), [
        NavigationInstructionKey.departPlain,
        NavigationInstructionKey.turnLeftPlain,
        NavigationInstructionKey.turnRightPlain,
      ]);
      expect(plan.steps[0].prompts.last.meters, 0);
    });

    test('in a row, mid-route, each move to the step before them, in travel '
        'order', () {
      final measured = cumulativeMeters(_corner);
      final plan = _plan(
        NavigationRoute(
          line: _corner,
          steps: [
            _step(0, 1, rest_schema.ManeuverType.depart),
            _step(1, 1, rest_schema.ManeuverType.turnLeft),
            _step(1, 1, rest_schema.ManeuverType.turnRight),
            _step(1, 2, rest_schema.ManeuverType.sharpLeft),
            _step(2, 2, rest_schema.ManeuverType.goal),
          ],
        ),
      );

      expect(_prompts(plan), [
        [
          (NavigationInstructionKey.departPlain, measured[1], 0),
          (NavigationInstructionKey.turnLeftPlain, promptMeters, 1),
          (NavigationInstructionKey.turnRightPlain, 0.0, 2),
          (NavigationInstructionKey.sharpLeftPlain, 0.0, 3),
        ],
        <(NavigationInstructionKey, double, int)>[],
        <(NavigationInstructionKey, double, int)>[],
        [(NavigationInstructionKey.goalPlain, promptMeters, 4)],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });

    test('opening the route drops the departure and moves the rest to the '
        'first step of length, due as it begins', () {
      final measured = cumulativeMeters(_corner);
      final plan = _plan(
        NavigationRoute(
          line: _corner,
          steps: [
            _step(0, 0, rest_schema.ManeuverType.depart),
            _step(0, 1, rest_schema.ManeuverType.turnLeft),
            _step(1, 2, rest_schema.ManeuverType.turnRight),
            _step(2, 2, rest_schema.ManeuverType.goal),
          ],
        ),
      );

      expect(_prompts(plan), [
        <(NavigationInstructionKey, double, int)>[],
        [
          (NavigationInstructionKey.turnLeftPlain, measured[1], 0),
          (NavigationInstructionKey.turnRightPlain, promptMeters, 1),
        ],
        [(NavigationInstructionKey.goalPlain, promptMeters, 2)],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });

    test('in a row opening the route move to the first step of length before '
        'its own prompts, in travel order', () {
      final measured = cumulativeMeters(_corner);
      final plan = _plan(
        NavigationRoute(
          line: _corner,
          steps: [
            _step(0, 0, rest_schema.ManeuverType.depart),
            _step(0, 0, rest_schema.ManeuverType.turnLeft),
            _step(0, 1, rest_schema.ManeuverType.slightRight),
            _step(1, 1, rest_schema.ManeuverType.turnRight),
            _step(1, 2, rest_schema.ManeuverType.continue_),
            _step(2, 2, rest_schema.ManeuverType.goal),
          ],
        ),
      );

      expect(_prompts(plan), [
        <(NavigationInstructionKey, double, int)>[],
        <(NavigationInstructionKey, double, int)>[],
        [
          (NavigationInstructionKey.turnLeftPlain, measured[1], 0),
          (NavigationInstructionKey.slightRightPlain, measured[1], 1),
          (NavigationInstructionKey.turnRightPlain, promptMeters, 2),
          (NavigationInstructionKey.continuePlain, 0.0, 3),
        ],
        <(NavigationInstructionKey, double, int)>[],
        [(NavigationInstructionKey.goalPlain, promptMeters, 4)],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });

    test('keeps its prompts where the route holds no step of length', () {
      final plan = _plan(
        const NavigationRoute(
          line: [
            [6.8652, 45.9237],
          ],
        ),
      );

      expect(_prompts(plan), [
        [
          (NavigationInstructionKey.departPlain, 0.0, 0),
          (NavigationInstructionKey.goalPlain, 0.0, 1),
        ],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });

    test('of vertices that name no place moves as any step of no length '
        'does', () {
      final plan = _plan(
        const NavigationRoute(
          line: [
            [0, 0],
            [double.nan, double.nan],
            [double.nan, double.nan],
            [0.01, 0],
          ],
          steps: [
            NavigationStep(
              fromIndex: 0,
              toIndex: 1,
              maneuver: rest_schema.ManeuverType.depart,
            ),
            NavigationStep(
              fromIndex: 1,
              toIndex: 2,
              maneuver: rest_schema.ManeuverType.continue_,
            ),
            NavigationStep(
              fromIndex: 2,
              toIndex: 3,
              maneuver: rest_schema.ManeuverType.turnRight,
            ),
            NavigationStep(
              fromIndex: 3,
              toIndex: 3,
              maneuver: rest_schema.ManeuverType.goal,
            ),
          ],
        ),
      );
      final length = haversineMeters([0, 0], [0.01, 0]);

      expect(_prompts(plan), [
        <(NavigationInstructionKey, double, int)>[],
        <(NavigationInstructionKey, double, int)>[],
        [
          (NavigationInstructionKey.continuePlain, length, 0),
          (NavigationInstructionKey.turnRightPlain, length, 1),
          (NavigationInstructionKey.goalPlain, promptMeters, 2),
        ],
        <(NavigationInstructionKey, double, int)>[],
      ]);
    });
  });
}
