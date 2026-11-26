import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A route that departs east for about 1.1 km, turns north for as long, and arrives at its end.
final FollowedRoute _turning = _followed(
  const NavigationRoute(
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
  ),
);

final GuidancePlan _plan = _planOf(_turning);

FollowedRoute _followed(NavigationRoute route) =>
    switch (followedRouteOf(route)) {
      final followed? => followed,
      null => throw StateError('no route to follow: $route'),
    };

GuidancePlan _planOf(FollowedRoute route) => switch (guidancePlanOf(route)) {
  final plan? => plan,
  null => throw StateError('no plan for $route'),
};

/// A traveller in [step] with [left] meters to its end.
NavigationProgress _at(int step, double left) => NavigationProgress(
  along: 0,
  step: step,
  next: step + 1,
  toManeuver: NavigationRemainder(distance: left, duration: null),
  toArrival: NavigationRemainder(distance: left, duration: null),
);

/// The id of the prompt due in [step] with [left] meters to its end.
int? _due(int step, double left) => duePrompt(_plan, _at(step, left))?.id;

void main() {
  final firstStep = _plan.steps[0].meters;

  test('before any position, the traveller stands at the route\'s start, '
      'where the departure is due', () {
    expect(firstStep, greaterThan(1000));
    final due = duePrompt(_plan, null);
    expect(due?.id, 0);
    expect(due?.instruction.key, NavigationInstructionKey.depart);
    expect(due?.instruction.name, 'Chemin');
  });

  test('the departure stands along the first step until the turn falls '
      'due', () {
    expect(_due(0, firstStep), 0);
    expect(_due(0, 500), 0);
    expect(_due(0, 100), 0);
    expect(_due(0, 55.01), 0);
  });

  test('a prompt falls due 5 m short of its trigger, 55 m before the '
      'maneuver', () {
    expect(_due(0, promptMeters + promptSlackMeters), 1);
    expect(_due(0, 40), 1);
    expect(_due(0, 0), 1);
    expect(promptSlackMeters, 5);
    final turn = duePrompt(_plan, _at(0, 30));
    expect(turn?.instruction.key, NavigationInstructionKey.turnLeft);
    expect(turn?.instruction.name, 'Sentier');
  });

  test('of the step\'s prompts due, the last wins', () {
    // A first step shorter than the lead: both prompts are due as it begins,
    // and the turn, the last, is the one standing.
    final short = _planOf(
      _followed(
        const NavigationRoute(
          line: [
            [0, 0],
            [0.0002, 0],
            [0.0002, 0.01],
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
              toIndex: 2,
              maneuver: rest_schema.ManeuverType.goal,
            ),
          ],
        ),
      ),
    );
    expect(short.steps[0].meters, lessThan(promptMeters));
    expect(short.steps[0].prompts.map((prompt) => prompt.id), [0, 1]);
    expect(duePrompt(short, null)?.id, 1);
  });

  test('the step read is the one progress names', () {
    final secondStep = _plan.steps[1].meters;
    expect(_due(1, secondStep), isNull, reason: 'the turn begins the step');
    expect(_due(1, 300), isNull);
    expect(_due(1, 55), 2, reason: 'the arrival, 55 m before the end');
    expect(
      [
        for (final step in _plan.steps)
          for (final prompt in step.prompts)
            if (prompt.id == 2) prompt.instruction.key,
      ],
      [NavigationInstructionKey.goalPlain],
    );
  });

  test('nothing is due from the last step', () {
    expect(_due(2, 0), isNull);
    expect(_due(7, 0), isNull, reason: 'a step past the plan is its last');
  });

  test('a distance that is no number finds nothing due', () {
    expect(_due(0, double.nan), isNull);
  });

  test('read from where Geo places a position on the route', () {
    final metersPerDegree = metersPerDegreeMeanSphere;
    final beforeTurn = navigationProgressAt(_turning, [
      0.01 - 40 / metersPerDegree,
      0,
    ], previous: 0);
    expect(beforeTurn.step, 0);
    expect(beforeTurn.toManeuver.distance, closeTo(40, 0.01));
    expect(duePrompt(_plan, beforeTurn)?.id, 1);

    final afterTurn = navigationProgressAt(_turning, [
      0.01,
      0.01 - 30 / metersPerDegree,
    ], previous: beforeTurn.along);
    expect(afterTurn.step, 1);
    expect(duePrompt(_plan, afterTurn)?.id, 2);
  });

  test('a plan of no step finds nothing due', () {
    expect(duePrompt(const GuidancePlan(steps: []), null), isNull);
  });
}
