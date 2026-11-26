import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.format.lnglat` writes rounded positions that name places; these hold
/// the edges `CONTRACT-GAPS.md` answers past its cases.
void main() {
  test('a position that names no place prints as none', () {
    expect(formatLngLat(const []), isNull);
    expect(formatLngLat(const [6.8652]), isNull);
    expect(formatLngLat(const [double.nan, 45.9237]), isNull);
    expect(formatLngLat(const [6.8652, double.infinity]), isNull);
  });

  test('an exact tie rounds half away from zero in either hemisphere', () {
    // 0.03125 is exactly halfway between two fourth places in binary.
    expect(formatLngLat(const [-0.03125, 0.03125]), '0.0313°N 0.0313°W');
    expect(formatLngLat(const [0.03125, -0.03125]), '0.0313°S 0.0313°E');
  });

  test("a decimal tie rounds the double's exact value, as toFixed does", () {
    // 45.12345 and 6.86525 are each a hair under the half as doubles.
    expect(formatLngLat(const [6.86525, 45.12345]), '45.1234°N 6.8652°E');
  });

  test('a latitude past a pole prints as written', () {
    expect(formatLngLat(const [6.5, 91.25]), '91.2500°N 6.5000°E');
    expect(formatLngLat(const [6.5, -100]), '100.0000°S 6.5000°E');
  });
}
