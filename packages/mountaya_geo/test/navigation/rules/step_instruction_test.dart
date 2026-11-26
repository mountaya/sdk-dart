import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

NavigationStep _step(rest_schema.ManeuverType maneuver, String? name) =>
    NavigationStep(fromIndex: 0, toIndex: 0, maneuver: maneuver, name: name);

void main() {
  test('a waypoint is said by its name, and plain where it has none', () {
    final named = stepInstruction(_step(waypointManeuver, 'Lac Blanc'));
    expect(named.key, NavigationInstructionKey.waypoint);
    expect(named.name, 'Lac Blanc');
    for (final none in [null, '', '-']) {
      final plain = stepInstruction(_step(waypointManeuver, none));
      expect(plain.key, NavigationInstructionKey.waypointPlain, reason: none);
      expect(plain.name, isNull);
    }
  });

  test('a waypoint is no maneuver a surface spells, and every other key '
      'stays its maneuver\'s', () {
    expect(
      stepInstruction(
        _step(rest_schema.ManeuverType.turnLeft, 'Route Blanche'),
      ).key,
      NavigationInstructionKey.turnLeft,
    );
    expect(
      stepInstruction(_step(rest_schema.ManeuverType('WAYPOINT'), null)).key,
      NavigationInstructionKey.unknownPlain,
    );
  });
}
