import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

final NavigationInstruction _depart = stepInstruction(
  const NavigationStep(
    fromIndex: 0,
    toIndex: 1,
    maneuver: rest_schema.ManeuverType.depart,
  ),
);

final NavigationInstruction _turn = stepInstruction(
  const NavigationStep(
    fromIndex: 1,
    toIndex: 2,
    maneuver: rest_schema.ManeuverType.turnLeft,
    name: 'Sentier',
  ),
);

GuidanceStep _step(List<GuidancePrompt> prompts, {double meters = 100}) =>
    GuidanceStep(meters: meters, instruction: _depart, prompts: prompts);

void main() {
  test('two plans, steps and prompts are equal where every member is, as '
      'Geo compares a number', () {
    GuidancePlan plan(double meters) => GuidancePlan(
      steps: [
        _step([
          GuidancePrompt(id: 0, instruction: _depart, meters: meters),
        ], meters: meters),
      ],
    );

    expect(plan(100), plan(100));
    expect(plan(100).hashCode, plan(100).hashCode);
    expect(plan(double.nan), plan(double.nan));
    expect(plan(0), isNot(plan(-0.0)));
    expect(plan(100), isNot(plan(101)));
    expect(
      GuidancePrompt(id: 0, instruction: _depart, meters: 50),
      isNot(GuidancePrompt(id: 1, instruction: _depart, meters: 50)),
    );
    expect(
      GuidancePrompt(id: 0, instruction: _depart, meters: 50),
      isNot(GuidancePrompt(id: 0, instruction: _turn, meters: 50)),
    );
  });
}
