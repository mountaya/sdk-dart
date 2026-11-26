import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.pixel-padding` pads well-formed boxes at a centre latitude that is a number in every
/// case; `CONTRACT-GAPS.md` answers the others without refusing any.
void main() {
  test('a box that is not four numbers answers four NaNs', () {
    for (final bounds in <List<double>>[
      [5, 45, 7],
      [5, 45, 7, 46, 1],
    ]) {
      final box = boundsWithPixelPadding(
        bounds,
        const PixelPadding.all(10),
        12,
        45,
      );
      expect(box, hasLength(4), reason: '$bounds');
      expect(box.every((edge) => edge.isNaN), isTrue, reason: '$bounds');
    }
  });

  test(
    'a centre latitude at no number answers latitudes at no number, the longitudes padded',
    () {
      final box = boundsWithPixelPadding(
        [5, 45, 7, 46],
        const PixelPadding.all(10),
        12,
        double.nan,
      );
      final padded = boundsWithPixelPadding(
        [5, 45, 7, 46],
        const PixelPadding.all(10),
        12,
        45.5,
      );
      expect([box[0], box[2]], [padded[0], padded[2]]);
      expect(box[1].isNaN && box[3].isNaN, isTrue);
    },
  );
}
