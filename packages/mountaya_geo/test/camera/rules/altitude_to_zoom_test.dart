import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.zoom-altitude` declares its zoom ceiling, 16, and its floor, 4, which its
/// conformance runner holds; these hold the clamp at both ends at other latitudes too.
void main() {
  test('an altitude too high for zoom 4 is held at the floor of 4', () {
    expect(altitudeToZoom(1e8, 0), 4);
    expect(altitudeToZoom(1e8, 60), 4);
  });

  test('an altitude too low for zoom 16 is held at the ceiling of 16', () {
    expect(altitudeToZoom(1, 45), 16);
    expect(altitudeToZoom(400, 45.9), 16);
  });

  test('an altitude between the two is not held', () {
    final zoom = altitudeToZoom(20000, 45);
    expect(zoom, greaterThan(4));
    expect(zoom, lessThan(16));
  });
}
