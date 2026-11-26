import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.corridor.meters-to-route` gives points that name places in every case;
/// this holds the edge `CONTRACT-GAPS.md` answers for the geo foundations.
void main() {
  test('a point that names no place is infinitely far from every route', () {
    const lines = [
      GeoJsonLineString([
        [6.86, 45.85],
        [6.9, 45.85],
      ]),
    ];
    for (final point in <List<double>>[
      const [6.88],
      const [],
      const [double.nan, 45.85],
      const [6.88, double.infinity],
      const [double.negativeInfinity, 45.85],
    ]) {
      expect(metersToRoute(point, lines), double.infinity, reason: '$point');
    }
  });
}
