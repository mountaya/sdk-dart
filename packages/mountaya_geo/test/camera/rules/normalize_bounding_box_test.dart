import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

bool _allNaN(List<double> values) => values.every((value) => value.isNaN);

/// `geo.camera.normalize-bounding-box` writes well-formed boxes in every case; `CONTRACT-GAPS.md`
/// answers the boxes no case writes without refusing any.
void main() {
  test('a box that is not four numbers answers four NaNs', () {
    for (final bounds in <List<double>>[
      [],
      [5, 45, 7],
      [5, 45, 7, 46, 1],
    ]) {
      final box = normalizeBoundingBox(bounds);
      expect(box, hasLength(4), reason: '$bounds');
      expect(_allNaN(box), isTrue, reason: '$bounds');
    }
  });

  test('a latitude at no number answers latitudes at no number', () {
    final box = normalizeBoundingBox([5, double.nan, 7, 46]);
    expect([box[0], box[2]], [5, 7]);
    expect(_allNaN([box[1], box[3]]), isTrue);
  });

  test('a longitude at no number answers longitudes at no number', () {
    final box = normalizeBoundingBox([double.nan, 45, 7, 46]);
    expect(_allNaN([box[0], box[2]]), isTrue);
    expect([box[1], box[3]], [45, 46]);
  });
}
