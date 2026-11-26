import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The first line of an itinerary, flat at 1,000 m.
const GeoJsonLineString _first = GeoJsonLineString([
  [6.0, 45.0, 1000.0],
  [6.01, 45.0, 1000.0],
]);

/// A line starting where [_first] ends, at the altitude [altitude], and flat.
GeoJsonLineString _second(double altitude) => GeoJsonLineString([
  [6.01, 45.0, altitude],
  [6.02, 45.0, altitude],
]);

/// The rows of the two legs, one line each, meeting at one distance and two
/// altitudes.
List<ItinerarySegmentRow> _rows(double altitude) {
  final second = _second(altitude);
  return itinerarySegmentRows(
    buildElevationSeries(GeoJsonGeometryCollection([_first, second])),
    [
      const ItineraryLeg(id: 'a', name: 'A', geometry: _first),
      ItineraryLeg(id: 'b', name: 'B', geometry: second),
    ],
  );
}

/// `geo.profile.segment-rows` reads every figure off one cumulative scan, and no
/// case states legs meeting at two altitudes; these hold the answer
/// `CONTRACT-GAPS.md` gives, as the native SDKs give it: the reading at the
/// seam is the earlier line's, so the jump is the next stretch's.
void main() {
  test(
    'a jump up between two lines is climb on the stretch after the seam',
    () {
      final rows = _rows(1060);
      expect(rows[0].metrics.sectionAscent, 0);
      expect(rows[0].metrics.sectionDescent, 0);
      expect(rows[1].metrics.sectionAscent, 60);
      expect(rows[1].metrics.sectionDescent, 0);
    },
  );

  test(
    'a jump down between two lines is loss on the stretch after the seam',
    () {
      final rows = _rows(940);
      expect(rows[0].metrics.sectionDescent, 0);
      expect(rows[1].metrics.sectionDescent, 60);
      expect(rows[1].metrics.sectionAscent, 0);
    },
  );

  test('the rows still sum to the itinerary\'s figures', () {
    final second = _second(1060);
    final totals = profileTotals(
      buildElevationSeries(GeoJsonGeometryCollection([_first, second])),
    );
    final rows = _rows(1060);
    expect(rows.last.metrics.ascent, totals.ascent);
    expect(rows.last.metrics.descent, totals.descent);
    expect(totals.ascent, 60);
  });
}
