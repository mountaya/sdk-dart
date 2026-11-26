import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

CameraPose _pose({double zoom = 12, double bearing = 30}) =>
    CameraPose(center: [6.86, 45.92], zoom: zoom, pitch: 60, bearing: bearing);

/// `geo.camera.swept-viewports` compares frames "exactly"; `CONTRACT-GAPS.md` reads that as the
/// relation a route compares by: `NaN` the same as `NaN`, and 0 another than -0.
void main() {
  test('a frame at no number captures a frame at no number', () {
    expect(
      capturesSweptViewports(
        [_pose(zoom: double.nan)],
        [_pose(zoom: double.nan)],
      ),
      isTrue,
    );
  });

  test('a frame at -0 captures no frame at 0', () {
    expect(
      capturesSweptViewports([_pose(bearing: -0.0)], [_pose(bearing: 0)]),
      isFalse,
    );
  });
}
