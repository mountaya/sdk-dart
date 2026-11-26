import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('an inert voice takes every instruction and every hush, in any order, '
      'and says nothing', () {
    const NavigationVoice voice = InertNavigationVoice();
    final instruction = stepInstruction(
      const NavigationStep(
        fromIndex: 0,
        toIndex: 1,
        maneuver: rest_schema.ManeuverType.turnLeft,
        name: 'Sentier',
      ),
    );

    expect(() {
      voice
        ..hush()
        ..say(instruction)
        ..say(instruction)
        ..hush();
    }, returnsNormally);
    expect(identical(voice, const InertNavigationVoice()), isTrue);
  });
}
