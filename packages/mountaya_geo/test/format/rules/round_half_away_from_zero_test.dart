import 'package:mountaya_geo/src/format/rules/round_half_away_from_zero.dart';
import 'package:test/test.dart';

void main() {
  test('a half rounds away from zero on the decimal value', () {
    expect(roundHalfAwayFromZero(0.85, 1), 0.9);
    expect(roundHalfAwayFromZero(2.675, 2), 2.68);
    expect(roundHalfAwayFromZero(-2.5, 0), -3);
    expect(roundHalfAwayFromZero(1.25, 1), 1.3);
  });

  test('a value that rounds to zero is positive zero', () {
    final rounded = roundHalfAwayFromZero(-0.3, 0);
    expect(rounded, 0);
    expect(rounded.isNegative, isFalse);
  });

  test('a value that is no finite number comes back as it is', () {
    expect(roundHalfAwayFromZero(double.infinity, 2), double.infinity);
    expect(roundHalfAwayFromZero(double.nan, 2).isNaN, isTrue);
  });
}
