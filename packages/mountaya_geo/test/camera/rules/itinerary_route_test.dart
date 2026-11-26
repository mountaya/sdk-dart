import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The REST segment [id] at [position] in its chain, holding [geojson] as the wire writes it.
rest_schema.ItinerarySegment _segment(
  String id,
  int position,
  Object? geojson,
) => rest_schema.ItinerarySegment.fromJson({
  'created_at': '1970-01-01T00:00:00Z',
  'created_by': {'id': 'user'},
  'id': id,
  'itinerary_id': 'itinerary',
  'mode': 'linestring',
  'name': id,
  'position': position,
  'revision': 1,
  'geojson': geojson,
});

Map<String, Object?> _lineString(List<List<double>> coordinates) => {
  'type': 'LineString',
  'coordinates': coordinates,
};

/// `geo.camera.itinerary-route` writes each segment as the members of a GeometryCollection, its
/// positions all apart; these hold the edges `CONTRACT-GAPS.md` answers for the wire's segment.
void main() {
  test(
    'two segments at one position are flown in the order they are listed',
    () {
      final route = itineraryRoute([
        _segment(
          'b',
          1,
          _lineString([
            [7, 46],
            [7.5, 46.5],
          ]),
        ),
        _segment(
          'a',
          1,
          _lineString([
            [6, 45],
            [6.5, 45.5],
          ]),
        ),
      ]);
      expect(route?.line, [
        [7, 46],
        [7.5, 46.5],
        [6, 45],
        [6.5, 45.5],
      ]);
      expect(route?.jumps, [2]);
    },
  );

  test('a segment whose geojson is a bare LineString flies its line', () {
    final route = itineraryRoute([
      _segment(
        'a',
        0,
        _lineString([
          [6, 45, 1200],
          [7, 46, 1500],
        ]),
      ),
    ]);
    expect(route?.line, [
      [6, 45],
      [7, 46],
    ]);
    expect(route?.elevations, [1200, 1500]);
  });

  test(
    'a segment whose geojson is a bare MultiLineString flies each of its lines',
    () {
      final route = itineraryRoute([
        _segment('a', 0, {
          'type': 'MultiLineString',
          'coordinates': [
            [
              [6, 45],
              [6.01, 45],
            ],
            [
              [6.02, 45],
              [6.03, 45],
            ],
          ],
        }),
      ]);
      expect(route?.line, hasLength(4));
      expect(route?.jumps, [2]);
    },
  );

  test('a segment with no geojson holds no line', () {
    expect(itineraryRoute([_segment('a', 0, null)]), isNull);
  });
}
