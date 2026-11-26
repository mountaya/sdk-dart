import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `CONTRACT-GAPS.md`, `geo.camera.route-content`: every Geo value compares as a route does, `NaN`
/// the same as `NaN` and 0 another than -0, its value included.
void main() {
  test('two bands whose value is no number are one, and hash alike', () {
    const band = InfoBand<double>(startKm: 0, endKm: 1.5, value: double.nan);
    const again = InfoBand<double>(startKm: 0, endKm: 1.5, value: double.nan);

    expect(band, again);
    expect(band.hashCode, again.hashCode);
  });

  test('a band at -0 is another than one at 0', () {
    expect(
      const InfoBand<double>(startKm: 0, endKm: 1.5, value: -0.0),
      isNot(const InfoBand<double>(startKm: 0, endKm: 1.5, value: 0.0)),
    );
  });
}
