import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/engines/measure_probe.dart';
import 'package:test/test.dart';

void main() {
  test('answers the position positionAtMeters places on the route\'s line, to '
      'the last digit, and measures nothing', () {
    const List<List<double>> line = [
      [6.86, 45.92, 1200],
      [double.nan, 45.92],
      [6.87, 45.93],
      [6.871],
      [6.88, 45.925],
    ];
    final route = followedRouteOf(const NavigationRoute(line: line));
    if (route == null) fail('no route to follow');
    final length = route.measured.last;
    final probe = MeasureProbe();
    final along = probe.inside(
      () => [
        for (var step = -1; step <= 101; step += 1)
          positionAtMetersRoute(route, length * step / 100),
      ],
    );
    expect(probe.lines, isEmpty);
    expect(along, [
      for (var step = -1; step <= 101; step += 1)
        positionAtMeters(line, length * step / 100),
    ]);
    expect(positionAtMetersRoute(route, double.nan), everyElement(isNaN));
  });

  test('crosses the antimeridian the short way round, as positionAtMeters '
      'does', () {
    const List<List<double>> line = [
      [179.9, 0],
      [-179.9, 0],
    ];
    final route = followedRouteOf(const NavigationRoute(line: line));
    if (route == null) fail('no route to follow');
    final halfway = route.measured.last / 2;
    expect(
      positionAtMetersRoute(route, halfway),
      positionAtMeters(line, halfway),
    );
    expect(positionAtMetersRoute(route, halfway)[0], closeTo(180, 1e-9));
  });
}
