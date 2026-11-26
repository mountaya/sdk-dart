import 'package:mountaya_geo/src/camera/rules/held_within.dart';
import 'package:test/test.dart';

void main() {
  test('a number at no value stays at no value, where num.clamp would order '
      'it above every number', () {
    expect(heldWithin(double.nan, -85, 85).isNaN, isTrue);
  });

  test('a number past an end is held at that end', () {
    expect(heldWithin(89, -85, 85), 85);
    expect(heldWithin(-89, -85, 85), -85);
    expect(heldWithin(12, -85, 85), 12);
  });
}
