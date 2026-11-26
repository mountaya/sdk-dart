import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  group('RouteGeometry', () {
    test('holds a vertex at -0 apart from one at 0', () {
      const a = RouteGeometry(
        line: [
          [0.0, 45],
          [1, 46],
        ],
      );
      const b = RouteGeometry(
        line: [
          [-0.0, 45],
          [1, 46],
        ],
      );
      expect(a == b, isFalse);
    });

    test('holds an elevation at no number the same as another, and hashes '
        'them alike', () {
      const a = RouteGeometry(
        line: [
          [6, 45],
          [7, 46],
        ],
        elevations: [double.nan, 1200],
      );
      const b = RouteGeometry(
        line: [
          [6, 45],
          [7, 46],
        ],
        elevations: [double.nan, 1200],
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('CameraPose', () {
    test('compares every field exactly, with no tolerance', () {
      const a = CameraPose(
        center: [6.86, 45.92],
        zoom: 12,
        pitch: 60,
        bearing: 30,
      );
      const b = CameraPose(
        center: [6.86, 45.92],
        zoom: 12.000000000001,
        pitch: 60,
        bearing: 30,
      );
      expect(a == b, isFalse);
    });
  });
}
