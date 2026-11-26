import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.corridor.distance-to-segment` gives positions that name places in every
/// case; this holds the edge `CONTRACT-GAPS.md` answers for the geo
/// foundations.
void main() {
  test('a position that names no place measures NaN', () {
    const start = [6.8652, 45.9237];
    const end = [6.9271, 45.9682];
    const point = [6.9, 45.9];
    for (final (point, start, end)
        in <(List<double>, List<double>, List<double>)>[
          (const [6.9], start, end),
          (point, const [], end),
          (point, start, const [double.nan, 45.9682]),
          (const [6.9, double.infinity], start, end),
        ]) {
      expect(
        distanceToSegment(point, start, end).isNaN,
        isTrue,
        reason: '$point $start $end',
      );
    }
  });
}
