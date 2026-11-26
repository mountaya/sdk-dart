import 'package:mountaya_geo/src/camera/rules/camera_distance_pixels.dart';
import 'package:mountaya_geo/src/camera/rules/ground_meters_per_pixel.dart';
import 'package:mountaya_geo/src/camera/rules/zoom_to_altitude.dart';
import 'package:test/test.dart';

/// `geo.camera.zoom-altitude` declares the field-of-view factor, 1.5, which the conformance runner
/// holds through the published conversions; these hold the rule that applies it.
void main() {
  test('the camera stands one and a half canvas heights from the screen', () {
    expect(cameraDistancePixels(800), 1200);
    expect(cameraDistancePixels(1), 1.5);
  });

  test('an altitude is the ground of a pixel across that distance', () {
    expect(
      zoomToAltitude(10, 0, viewportHeightPixels: 1) /
          groundMetersPerPixel(10, 0),
      closeTo(1.5, 1e-12),
    );
  });

  test('a canvas of no height reads the nominal one', () {
    expect(cameraDistancePixels(0), cameraDistancePixels(800));
    expect(cameraDistancePixels(double.nan), cameraDistancePixels(800));
  });
}
