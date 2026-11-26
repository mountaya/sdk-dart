import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A line of two legs, each 0.7745 km.
final GeoJsonLineString _line = GeoJsonLineString([
  [6.86, 45.85],
  [6.87, 45.85],
  [6.88, 45.85],
]);

/// The REST segment along [geometry], every other member the type requires a
/// placeholder no rule reads.
rest_schema.ItinerarySegment _segment(GeoJsonGeometry? geometry) =>
    rest_schema.ItinerarySegment.fromJson({
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'geojson': geometry?.toJson(),
      'id': 'segment',
      'itinerary_id': 'itinerary',
      'mode': 'linestring',
      'name': 'segment',
      'position': 0,
      'revision': 1,
    });

/// The bands of [segments], each a geometry and the ranges read off the
/// segment along it.
List<InfoBand<T>> _bandsOf<T>(
  List<(GeoJsonGeometry?, List<InfoRange<T>>)> segments,
) {
  final ranges =
      Map<rest_schema.ItinerarySegment, List<InfoRange<T>>>.identity();
  final read = <rest_schema.ItinerarySegment>[];
  for (final (geometry, held) in segments) {
    final segment = _segment(geometry);
    read.add(segment);
    ranges[segment] = held;
  }
  return buildInfoBands(read, ranges: (segment) => ranges[segment]);
}

/// The bands of [segments], each a geometry and its ranges.
List<InfoBand<String>> _bands(
  List<(GeoJsonGeometry?, List<InfoRange<String>>)> segments,
) => _bandsOf(segments);

/// `geo.profile.info-bands` gives indexes within or past a line of two vertices or more; these hold
/// the edges `CONTRACT-GAPS.md` answers past them, as both native SDKs answer them.
void main() {
  test('an index under zero reads the first vertex', () {
    final bands = _bands([
      (_line, const [InfoRange(fromIndex: -3, toIndex: 1, value: 'asphalt')]),
    ]);

    expect(bands, hasLength(1));
    expect(bands.single.startKm, 0);
    expect(bands.single.endKm, closeTo(0.7745, 1e-4));
  });

  test(
    'a segment of fewer than two vertices yields no band, and the axis goes on',
    () {
      final bands = _bands([
        (_line, const [InfoRange(fromIndex: 0, toIndex: 1, value: 'asphalt')]),
        (
          GeoJsonLineString([
            [6.88, 45.85],
          ]),
          const [InfoRange(fromIndex: 0, toIndex: 1, value: 'gravel')],
        ),
        (null, const [InfoRange(fromIndex: 0, toIndex: 1, value: 'ground')]),
        (_line, const [InfoRange(fromIndex: 1, toIndex: 2, value: 'asphalt')]),
      ]);

      expect([for (final band in bands) band.value], ['asphalt', 'asphalt']);
      expect(bands.last.startKm, closeTo(2 * 0.7745 + 0.7745, 1e-3));
      expect(bands.last.endKm, closeTo(4 * 0.7745, 1e-3));
    },
  );

  // `CONTRACT-GAPS.md`, `geo.profile.info-bands`: a number is compared by the same-number
  // relation, so two `NaN` slopes merge and 0 and -0 do not.
  group('a numeric value is compared as every Geo value is', () {
    List<InfoBand<double>> slopes(List<InfoRange<double>> ranges) =>
        _bandsOf([(_line, ranges)]);

    test('two adjacent slopes that are no number merge into one band', () {
      final bands = slopes(const [
        InfoRange(fromIndex: 0, toIndex: 1, value: double.nan),
        InfoRange(fromIndex: 1, toIndex: 2, value: double.nan),
      ]);

      expect(bands, hasLength(1));
      expect(bands.single.startKm, 0);
      expect(bands.single.endKm, closeTo(2 * 0.7745, 1e-3));
      expect(bands.single.value.isNaN, isTrue);
    });

    test('a slope of 0 and one of -0 are two bands', () {
      final bands = slopes(const [
        InfoRange(fromIndex: 0, toIndex: 1, value: 0.0),
        InfoRange(fromIndex: 1, toIndex: 2, value: -0.0),
      ]);

      expect(bands, hasLength(2));
      expect(bands.first.value.isNegative, isFalse);
      expect(bands.last.value.isNegative, isTrue);
    });
  });
}
