import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('the cursor reads its distance, then its elevation', () {
    const point = ElevationPoint(
      distance: 1500,
      elevation: 1234,
      lngLat: [6.0, 45.0],
      index: 3,
    );
    const units = UnitPreferences(language: 'en');
    expect(
      profileCursorText(point, units),
      '${formatDistance(1500, units)}, ${formatElevation(1234, units)}',
    );
  });
}
