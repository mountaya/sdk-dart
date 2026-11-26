import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.route-geometry` reads positions along lines that name places in every case;
/// `CONTRACT-GAPS.md` answers a line that names none with `[NaN, NaN]`.
void main() {
  test('a line none of whose vertices names a place answers [NaN, NaN]', () {
    for (final line in <List<List<double>>>[
      [
        [double.nan, 45],
        [6, double.infinity],
      ],
      [
        [6],
      ],
      [],
    ]) {
      final position = positionAtMeters(line, 10);
      expect(position, hasLength(2), reason: '$line');
      expect(position.every((value) => value.isNaN), isTrue, reason: '$line');
    }
  });

  test('a distance at no number answers [NaN, NaN]', () {
    final position = positionAtMeters([
      [6, 45],
      [7, 46],
    ], double.nan);
    expect(position, hasLength(2));
    expect(position.every((value) => value.isNaN), isTrue);
  });
}
