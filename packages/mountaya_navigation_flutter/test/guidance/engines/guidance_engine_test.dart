import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';
import 'package:mountaya_navigation_flutter/src/guidance/engines/guidance_engine.dart';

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

FollowedRoute _followed(NavigationRoute route) =>
    switch (followedRouteOf(route)) {
      final followed? => followed,
      null => throw StateError('no route to follow: $route'),
    };

/// A position [meters] west of the turn, on the first step.
List<double> _beforeTurn(double meters) => [
  0.01 - meters / metersPerDegreeMeanSphere,
  0,
];

/// The state of a navigation in [status] on [route], read at [position] where one is given.
NavigationState _state(
  FollowedRoute route,
  NavigationStatus status, [
  List<double>? position,
]) => NavigationState(
  status: status,
  route: route,
  progress: position == null
      ? null
      : navigationProgressAt(route, position, previous: 0),
);

/// A voice that keeps every instruction it is handed, and counts each hush.
final class _RecordingVoice implements NavigationVoice {
  final List<NavigationInstruction> said = [];
  int hushed = 0;

  @override
  void say(NavigationInstruction instruction) => said.add(instruction);

  @override
  void hush() => hushed += 1;
}

void main() {
  test('a route followed is laid out afresh, the voice hushed, and the same '
      'route again is no new one', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(_turning);

    expect(guidance.follow(route), isTrue);
    expect(guidance.route, same(route));
    expect(guidance.plan?.steps, hasLength(3));
    expect(voice.hushed, 1);

    expect(guidance.follow(_followed(_turning)), isFalse);
    expect(voice.hushed, 1, reason: 'a route holding the same is the same');

    expect(guidance.follow(null), isTrue);
    expect(guidance.route, isNull);
    expect(guidance.plan, isNull);
    expect(voice.hushed, 2);
    expect(guidance.follow(null), isFalse);
  });

  test('the departure is said at the route\'s start before any position, '
      'and each prompt once per route', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(_turning);
    guidance.follow(route);

    guidance.guide(_state(route, NavigationStatus.navigating));
    expect(voice.said.map((instruction) => instruction.key), [
      NavigationInstructionKey.depart,
    ]);

    guidance
      ..guide(_state(route, NavigationStatus.navigating, [0.001, 0]))
      ..guide(_state(route, NavigationStatus.navigating, _beforeTurn(100)));
    expect(voice.said, hasLength(1), reason: 'the departure stands, said');

    guidance
      ..guide(_state(route, NavigationStatus.navigating, _beforeTurn(54)))
      ..guide(_state(route, NavigationStatus.navigating, _beforeTurn(20)));
    expect(voice.said.map((instruction) => instruction.key), [
      NavigationInstructionKey.depart,
      NavigationInstructionKey.turnLeft,
    ]);
    expect(voice.said.last.name, 'Sentier');
  });

  test('nothing is said but while navigating', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(_turning);
    guidance.follow(route);

    for (final status in NavigationStatus.values) {
      if (status == NavigationStatus.navigating) continue;
      guidance.guide(_state(route, status, _beforeTurn(20)));
    }
    expect(voice.said, isEmpty);

    guidance.guide(_state(route, NavigationStatus.navigating, _beforeTurn(20)));
    expect(voice.said.map((instruction) => instruction.key), [
      NavigationInstructionKey.turnLeft,
    ]);
  });

  test('a new route says its prompts again, and a state of a route not '
      'guided says nothing', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(_turning);
    guidance
      ..follow(route)
      ..guide(_state(route, NavigationStatus.navigating));

    final other = _followed(
      const NavigationRoute(
        line: [
          [0, 0],
          [0.02, 0],
        ],
      ),
    );
    guidance.guide(_state(other, NavigationStatus.navigating));
    expect(voice.said, hasLength(1));

    guidance
      ..follow(other)
      ..guide(_state(other, NavigationStatus.navigating));
    expect(voice.said.map((instruction) => instruction.key), [
      NavigationInstructionKey.depart,
      NavigationInstructionKey.departPlain,
    ]);
    expect(voice.hushed, 2);

    guidance
      ..follow(route)
      ..guide(_state(route, NavigationStatus.navigating));
    expect(voice.said, hasLength(3), reason: 'a route followed again is new');
  });

  test('a route whose vertices name no place is guided by no plan', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(
      const NavigationRoute(
        line: [
          [double.nan, 0],
          [1],
        ],
      ),
    );

    expect(guidance.follow(route), isTrue);
    expect(guidance.plan, isNull);
    guidance.guide(_state(route, NavigationStatus.navigating));
    expect(voice.said, isEmpty);
  });

  test('a halt forgets the route and hushes the voice', () {
    final voice = _RecordingVoice();
    final guidance = GuidanceEngine(voice: voice);
    final route = _followed(_turning);
    guidance
      ..follow(route)
      ..guide(_state(route, NavigationStatus.navigating))
      ..halt();

    expect(guidance.route, isNull);
    expect(guidance.plan, isNull);
    expect(voice.hushed, 2);

    guidance.guide(_state(route, NavigationStatus.navigating));
    expect(voice.said, hasLength(1), reason: 'nothing is guided after a halt');
    guidance
      ..follow(route)
      ..guide(_state(route, NavigationStatus.navigating));
    expect(voice.said, hasLength(2), reason: 'the route followed again is new');
  });
}
