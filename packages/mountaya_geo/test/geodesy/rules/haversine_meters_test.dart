import 'dart:math' as math;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.geodesy.haversine` gives positions that name places in every case; these hold the edges
/// `CONTRACT-GAPS.md` answers for the geo foundations, as `sdk-swift` answers them.
void main() {
  test('a position short of a longitude or a latitude measures NaN', () {
    expect(haversineMeters([6.86], [6.87, 45.83]).isNaN, isTrue);
    expect(haversineMeters([6.86, 45.83], const []).isNaN, isTrue);
  });

  test('a position with a coordinate that is not finite measures NaN', () {
    expect(haversineMeters([double.nan, 45.83], [6.87, 45.83]).isNaN, isTrue);
    expect(
      haversineMeters([6.86, 45.83], [6.87, double.infinity]).isNaN,
      isTrue,
    );
    expect(
      haversineMeters([double.negativeInfinity, 45.83], [6.87, 45.83]).isNaN,
      isTrue,
    );
  });

  test('one place written on both sides of a pole measures zero', () {
    // Rounding leaves the term a hair under zero here, where the root has no answer.
    expect(haversineMeters([0, 89], [180, 91]), 0);
    expect(haversineMeters([10, -89.5], [190, -90.5]), 0);
  });

  test('two antipodes measure half the circumference', () {
    expect(
      haversineMeters([0, 0], [180, 0]),
      closeTo(math.pi * earthRadiusMeters, 1e-6),
    );
    expect(
      haversineMeters([33.3, 45.1], [-146.7, -45.1]),
      closeTo(math.pi * earthRadiusMeters, 1e-6),
    );
  });

  test('an altitude is no part of the distance', () {
    expect(
      haversineMeters([6.86, 45.83, 4808], [6.87, 45.84, 1035]),
      haversineMeters([6.86, 45.83], [6.87, 45.84]),
    );
  });
}
