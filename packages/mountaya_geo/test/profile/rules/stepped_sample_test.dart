import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

List<ElevationPoint> _points(int count) => [
  for (var index = 0; index < count; index += 1)
    ElevationPoint(
      distance: index * 100.0,
      elevation: 1000,
      lngLat: const [6.0, 45.0],
      index: index,
    ),
];

void main() {
  const window = ProfileRange(from: 150, to: 450);

  test(
    'a step starts at the window\'s first sample where no cursor stands',
    () {
      expect(steppedSample(_points(10), window, cursor: null, by: 1), 2);
    },
  );

  test('a step moves a sample, held to the window\'s samples', () {
    expect(steppedSample(_points(10), window, cursor: 3, by: 1), 4);
    expect(steppedSample(_points(10), window, cursor: 4, by: 1), 4);
    expect(steppedSample(_points(10), window, cursor: 2, by: -1), 2);
  });

  test('a window holding no sample steps nowhere', () {
    expect(
      steppedSample(
        _points(10),
        const ProfileRange(from: 110, to: 190),
        cursor: null,
        by: 1,
      ),
      isNull,
    );
  });
}
