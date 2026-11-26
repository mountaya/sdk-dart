import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// An itinerary of two lines meeting at one distance and two altitudes, flat
/// at 1,000 m and then at 1,060 m.
const GeoJsonGeometryCollection _chain = GeoJsonGeometryCollection([
  GeoJsonLineString([
    [6.0, 45.0, 1000.0],
    [6.01, 45.0, 1000.0],
  ]),
  GeoJsonLineString([
    [6.01, 45.0, 1060.0],
    [6.02, 45.0, 1060.0],
  ]),
]);

/// `geo.profile.waypoint-rows` reads every figure off one cumulative scan, and no
/// case states lines meeting at two altitudes; this holds the answer
/// `CONTRACT-GAPS.md` gives, as the native SDKs give it: the reading at the
/// seam is the earlier line's, so the jump is the next stretch's.
void main() {
  test('a place at the seam reads the earlier line, and the jump is climb on '
      'the stretch after it', () {
    final series = buildElevationSeries(_chain);
    final seam = series.points[1].distance;
    expect(series.points[2].distance, seam);
    final rows = itineraryWaypointRows(series, _chain, [
      ProfilePlace(
        placement: ProfileWaypointAtDistance(id: 'seam', distance: seam),
      ),
      ProfilePlace(
        placement: ProfileWaypointAtDistance(
          id: 'end',
          distance: series.totalDistance,
        ),
      ),
    ]);
    expect(rows[0].metrics.altitude, 1000);
    expect(rows[0].metrics.sectionAscent, 0);
    expect(rows[0].metrics.ascent, 0);
    expect(rows[1].metrics.altitude, 1060);
    expect(rows[1].metrics.sectionAscent, 60);
    expect(rows[1].metrics.ascent, 60);
    expect(rows.last.metrics.ascent, profileTotals(series).ascent);
  });
}
