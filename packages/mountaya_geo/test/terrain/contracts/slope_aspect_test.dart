import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('flat ground, which faces nowhere, is another value than a slope '
      'facing north', () {
    const flat = SlopeAspect(slope: 0, aspect: null);
    const north = SlopeAspect(slope: 0, aspect: 0);
    expect(flat == north, isFalse);
  });

  test('two readings of one slope are one value', () {
    const a = SlopeAspect(slope: 5.1, aspect: 180);
    const b = SlopeAspect(slope: 5.1, aspect: 180);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });
}
