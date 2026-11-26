import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a Dart backend reaches both pure packages through their barrels', () {
    const GeoJsonGeometry summit = GeoJsonPoint([6.8652, 45.8326]);
    expect(summit.type, 'Point');
    expect(
      haversineMeters(const [6.8652, 45.8326], const [6.8652, 45.8326]),
      0,
    );
  });
}
