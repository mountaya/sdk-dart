import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.route-geometry` measures positions that name places in every case; `CONTRACT-GAPS.md`
/// answers a bearing from one that names none with `NaN`.
void main() {
  test('a position that names no place has a bearing at no number', () {
    expect(bearingDegrees([double.nan, 45], [6, 46]).isNaN, isTrue);
    expect(bearingDegrees([6, 45], [6, double.infinity]).isNaN, isTrue);
    expect(bearingDegrees([6], [6, 46]).isNaN, isTrue);
    expect(bearingDegrees(const [], [6, 46]).isNaN, isTrue);
  });
}
