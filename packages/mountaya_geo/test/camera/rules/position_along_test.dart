import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/contracts/placed_line.dart';
import 'package:mountaya_geo/src/camera/rules/position_along.dart';
import 'package:test/test.dart';

void main() {
  const List<List<double>> line = [
    [179.98, -0.01, 1500],
    [double.nan, 0],
    [179.995, 0.0],
    [1],
    [-179.99, 0.01],
    [-179.97, 0.012],
  ];

  test('answers the position positionAtMeters places, to the last digit, '
      'from the measurement it is handed', () {
    final placed = PlacedLine.of(line, cumulativeMeters(line));
    final length = routeLengthMeters(line);
    for (var step = -2; step <= 102; step += 1) {
      final meters = length * step / 100;
      expect(
        positionAlong(placed, meters),
        positionAtMeters(line, meters),
        reason: '$meters m along',
      );
    }
    expect(positionAlong(placed, length / 2)[0], greaterThan(180));
  });

  test('a line with no vertex that names a place, or a distance that is NaN, '
      'answers a position that names none', () {
    const List<List<double>> nowhere = [
      [double.nan, 0],
    ];
    expect(
      positionAlong(PlacedLine.of(nowhere, cumulativeMeters(nowhere)), 3),
      everyElement(isNaN),
    );
    expect(
      positionAlong(PlacedLine.of(line, cumulativeMeters(line)), double.nan),
      everyElement(isNaN),
    );
  });
}
