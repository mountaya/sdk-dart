import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('the contract\'s 34 keys, each id once, in the order of their ids', () {
    final ids = [for (final key in NavigationInstructionKey.values) key.id];

    expect(ids, hasLength(34));
    expect(ids.toSet(), hasLength(34));
    expect(ids, [...ids]..sort());
    expect(ids, containsAllInOrder(['waypoint', 'waypointPlain']));
  });

  test('each value is the camel-cased spelling of its id, but continue_, '
      'whose id is the reserved word continue', () {
    String camel(String id) => id.replaceAllMapped(
      RegExp('-([a-z])'),
      (match) => (match[1] ?? '').toUpperCase(),
    );
    for (final key in NavigationInstructionKey.values) {
      if (key == NavigationInstructionKey.continue_) {
        expect(key.name, 'continue_');
        expect(key.id, 'continue');
      } else {
        expect(key.name, camel(key.id));
      }
    }
  });

  test('a key takes the name exactly where it is not a Plain twin, and the '
      'exit exactly at a roundabout exit', () {
    for (final key in NavigationInstructionKey.values) {
      expect(
        key.arguments.contains(NavigationInstructionArgument.name),
        !key.id.endsWith('Plain'),
        reason: key.id,
      );
      expect(
        key.arguments.contains(NavigationInstructionArgument.exit),
        key.id.startsWith('roundaboutExit'),
        reason: key.id,
      );
    }
  });
}
