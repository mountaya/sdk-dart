import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('answers the quotient IEEE 754 gives where the spread overflows', () {
    // Both the spread and the cost's distance overflow to infinity, whose
    // quotient is no number; the distance alone finite reads the least.
    expect(matrixLineWidth(1e308, -1e308, 1e308).isNaN, isTrue);
    expect(matrixLineWidth(0, -1e308, 1e308), 1);
  });

  test('draws the least at a negative infinity of a bound', () {
    expect(matrixLineWidth(5, double.negativeInfinity, 10), 1);
  });
}
