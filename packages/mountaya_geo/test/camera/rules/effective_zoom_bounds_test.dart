import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.zoom-bounds` reads zoom ranges that are numbers in every case; `CONTRACT-GAPS.md`
/// answers a range at no number with zoom ends at no number, nothing refused.
void main() {
  test('a zoom range at no number answers zoom ends at no number', () {
    final both = effectiveZoomBounds(double.nan, double.nan);
    expect(both.minZoom.isNaN && both.maxZoom.isNaN, isTrue);

    final floor = effectiveZoomBounds(double.nan, 18);
    expect(floor.minZoom.isNaN && floor.maxZoom.isNaN, isTrue);
  });

  test(
    'a ceiling at no number answers a ceiling at no number, the floor kept',
    () {
      final bounds = effectiveZoomBounds(5, double.nan);
      expect(bounds.minZoom, 5);
      expect(bounds.maxZoom.isNaN, isTrue);
    },
  );
}
