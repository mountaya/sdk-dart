import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.camera.max-bounds-refusal` judges the raw edges of a lock; `CONTRACT-GAPS.md` answers the
/// lock drawn upside down, and the whole world as the map writes it before it asks.
void main() {
  test('a lock drawn upside down is not refused', () {
    expect(refusesMaxBounds([5, 46, 7, 45]), isFalse);
  });

  test(
    'the whole world written as a lock is not refused where its raw edges are',
    () {
      expect(refusesMaxBounds([-180, -60, 180, 60]), isTrue);
      final world = maxBoundsLongitudes(-180, 180);
      expect(refusesMaxBounds([world[0], -60, world[1], 60]), isFalse);
    },
  );

  test(
    'a west edge at the western infinity is written as a lock that is not refused',
    () {
      expect(refusesMaxBounds([double.negativeInfinity, -60, 5, 60]), isTrue);
      final world = maxBoundsLongitudes(double.negativeInfinity, 5);
      expect(refusesMaxBounds([world[0], -60, world[1], 60]), isFalse);
    },
  );

  test('a lock that is not four numbers is refused', () {
    expect(refusesMaxBounds([5, 45, 7]), isTrue);
    expect(refusesMaxBounds([5, 45, 7, 46, 1]), isTrue);
  });
}
