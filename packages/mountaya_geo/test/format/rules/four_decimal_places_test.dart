import 'package:mountaya_geo/src/format/rules/four_decimal_places.dart';
import 'package:test/test.dart';

void main() {
  test('an exact half takes the larger place', () {
    expect(fourDecimalPlaces(0.03125), '0.0313');
    expect(fourDecimalPlaces(0.00005), '0.0001');
  });

  test('a carry reaches the whole digits', () {
    expect(fourDecimalPlaces(9.99999), '10.0000');
  });

  test('a large magnitude is written in full', () {
    expect(fourDecimalPlaces(1e22), '10000000000000000000000.0000');
  });

  test('zero is written with four places', () {
    expect(fourDecimalPlaces(0), '0.0000');
  });
}
