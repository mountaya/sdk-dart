import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/contracts/placed_line.dart';
import 'package:test/test.dart';

void main() {
  test(
    'keeps the vertices that name a place, each at the distance the line '
    'measures to it, the one a measurement of those vertices alone answers',
    () {
      const List<List<double>> line = [
        [double.nan, 0],
        [6.86, 45.92, 1200],
        [6.87],
        [6.87, 45.93],
        [double.infinity, 45.93],
        [6.88, 45.925],
      ];
      final placed = PlacedLine.of(line, cumulativeMeters(line));
      expect(placed.length, 3);
      expect(placed.indices, [1, 3, 5]);
      expect(placed.longitudes, [6.86, 6.87, 6.88]);
      expect(placed.latitudes, [45.92, 45.93, 45.925]);
      expect(
        placed.meters,
        cumulativeMeters(const [
          [6.86, 45.92],
          [6.87, 45.93],
          [6.88, 45.925],
        ]),
      );
      expect(placed.toString(), 'PlacedLine(length: 3)');
    },
  );

  test('a line with no vertex that names a place keeps none', () {
    const List<List<double>> line = [
      [double.nan, 0],
      [1],
    ];
    expect(PlacedLine.of(line, cumulativeMeters(line)).length, 0);
  });
}
