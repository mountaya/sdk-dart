import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/corridor/contracts/segment_foot.dart';
import 'package:mountaya_geo/src/corridor/rules/foot_around.dart';
import 'package:test/test.dart';

void main() {
  test('writes the foot of the point on the segment, its distance in ground '
      'meters and the fraction it stands at', () {
    final foot = SegmentFoot();
    // A segment 0.002 degrees east along the equator, the point 0.001 north of its middle.
    footAround(foot, 0.001, 0.001, metersPerDegreeMeanSphere, 0, 0, 0.002, 0);
    expect(foot.fraction, 0.5);
    expect(foot.distance, closeTo(metersPerDegreeMeanSphere * 0.001, 1e-9));

    // The same foot is written over by the next segment, past its far end.
    footAround(foot, 0.003, 0, metersPerDegreeMeanSphere, 0, 0, 0.002, 0);
    expect(foot.fraction, 1);
    expect(foot.distance, closeTo(metersPerDegreeMeanSphere * 0.001, 1e-9));
  });

  test('a segment across the antimeridian is measured the short way round', () {
    final foot = SegmentFoot();
    footAround(
      foot,
      180,
      0,
      metersPerDegreeMeanSphere,
      179.999,
      0,
      -179.999,
      0,
    );
    expect(foot.fraction, closeTo(0.5, 1e-9));
    expect(foot.distance, closeTo(0, 1e-6));
    expect(
      foot.distance,
      metersToRoute(
        [180, 0],
        [
          const GeoJsonLineString([
            [179.999, 0],
            [-179.999, 0],
          ]),
        ],
      ),
    );
  });
}
