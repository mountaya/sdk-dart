import 'package:mountaya_geo/src/format/rules/is_grouped.dart';
import 'package:test/test.dart';

void main() {
  test('a minimum of 1 groups from 1,000', () {
    expect(isGrouped(999, 1), isFalse);
    expect(isGrouped(1000, 1), isTrue);
    expect(isGrouped(-1000, 1), isTrue);
  });

  test('a minimum of 2 groups from 10,000', () {
    expect(isGrouped(9999.9, 2), isFalse);
    expect(isGrouped(10000, 2), isTrue);
    expect(isGrouped(-10000, 2), isTrue);
  });

  test('a value that is no number is never grouped', () {
    expect(isGrouped(double.nan, 1), isFalse);
  });
}
