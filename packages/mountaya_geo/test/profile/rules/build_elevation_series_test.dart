import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.elevation-series` keeps the later of two samples a slot stands halfway between;
/// `CONTRACT-GAPS.md` names the pairs where a slot computed in floating point falls a hair under
/// the half, and both native SDKs compute it in whole numbers, as this SDK does.
void main() {
  test('a slot exactly halfway keeps the later sample, 504 samples to 499', () {
    // Slot 249 stands at 249 * 503 / 498, which is 251.5, and a double reads it under the half.
    expect(249 * ((504 - 1) / (499 - 1)), lessThan(251.5));
    // A line that climbs a meter a vertex from zero, so an elevation names its vertex.
    final series = buildElevationSeries(
      GeoJsonLineString([
        for (var i = 0; i < 504; i++) [i / 1000, 45, i.toDouble()],
      ]),
      maxPoints: 499,
    );
    expect(series.points, hasLength(499));
    expect(series.points[249].elevation, 252);
    expect(series.points[249].index, 249);
  });
}
