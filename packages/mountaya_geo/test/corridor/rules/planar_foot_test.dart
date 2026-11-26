import 'package:mountaya_geo/src/corridor/rules/planar_foot.dart';
import 'package:test/test.dart';

void main() {
  test('the foot is its fraction and the distance to it, each answered on its '
      'own as the same number', () {
    for (final (pointX, pointY, startX, startY, endX, endY) in [
      (0.0, 1.0, -1.0, 0.0, 1.0, 0.0),
      (3.0, 4.0, 0.0, 0.0, 1.0, 1.0),
      (-2.0, 0.5, 0.0, 0.0, 1.0, 0.0),
      (0.3, 0.7, 2.0, 2.0, 2.0, 2.0),
    ]) {
      final foot = planarFoot(pointX, pointY, startX, startY, endX, endY);
      final fraction = planarFootFraction(
        pointX,
        pointY,
        startX,
        startY,
        endX,
        endY,
      );
      expect(foot.fraction, fraction);
      expect(
        foot.distance,
        planarFootDistance(
          pointX,
          pointY,
          startX,
          startY,
          endX,
          endY,
          fraction,
        ),
      );
    }
    expect(planarFoot(0, 1, -1, 0, 1, 0), (fraction: 0.5, distance: 1.0));
    expect(planarFoot(-2, 0, 0, 0, 1, 0), (fraction: 0.0, distance: 2.0));
  });
}
