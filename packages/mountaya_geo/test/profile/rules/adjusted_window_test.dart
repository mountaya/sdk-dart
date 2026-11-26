import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a step is a twentieth of the itinerary', () {
    expect(navigatorStep(10000), 500);
  });

  test('an adjustment moves one end, held to the itinerary', () {
    const shown = ProfileRange(from: 2000, to: 6000);
    expect(
      adjustedWindow(shown, isStart: true, byMeters: 500, totalDistance: 10000),
      const ProfileRange(from: 2500, to: 6000),
    );
    expect(
      adjustedWindow(
        shown,
        isStart: false,
        byMeters: 9000,
        totalDistance: 10000,
      ),
      const ProfileRange(from: 2000, to: 10000),
    );
  });
}
