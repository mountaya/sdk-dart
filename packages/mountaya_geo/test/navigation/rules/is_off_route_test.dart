import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// CONTRACT-GAPS, `geo.navigation.off-route`: a distance that is no number.
void main() {
  test('a distance that is no number is past no threshold', () {
    expect(isOffRoute(double.nan), isFalse);
  });

  test('an infinite distance is past it', () {
    expect(isOffRoute(double.infinity), isTrue);
  });

  test('a route with no line is infinitely far, so off it everywhere', () {
    expect(isOffRouteAt([6.88, 45.85], const []), isTrue);
    expect(isOffRouteAt([6.88, 45.85], const [GeoJsonLineString([])]), isTrue);
  });

  test('a position that names no place is infinitely far from every '
      'route', () {
    const line = GeoJsonLineString([
      [6.86, 45.85],
      [6.9, 45.85],
    ]);
    expect(isOffRouteAt([double.nan, 45.85], const [line]), isTrue);
  });
}
