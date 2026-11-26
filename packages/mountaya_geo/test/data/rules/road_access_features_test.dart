/// `geo.data.road-access-stretches` holds the cutting; these hold what each
/// piece is answered as: a GeoJSON feature a renderer's source takes, its
/// stretch's kind under `kind` as the contract spells it.
library;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('each piece is a LineString feature carrying its kind', () {
    final features = roadAccessFeatures(
      const GeoJsonLineString([
        [6.86, 45.83],
        [6.87, 45.84],
        [6.88, 45.85],
      ]),
      [
        rest_schema.RoadAccessInfo(
          from_index: 1,
          to_index: 2,
          values: const [rest_schema.RoadAccessRestrictionType.destination],
        ),
      ],
    );
    expect(features, hasLength(1));
    expect(features.single.properties, {'kind': 'local-access'});
    expect(features.single.toJson(), {
      'geometry': {
        'coordinates': [
          [6.87, 45.84],
          [6.88, 45.85],
        ],
        'type': 'LineString',
      },
      'properties': {'kind': 'local-access'},
      'type': 'Feature',
    });
  });

  test('no stretch, and no info, cut nothing', () {
    const line = GeoJsonLineString([
      [0, 0],
      [1, 1],
    ]);
    expect(roadAccessFeatures(line, null), isEmpty);
    expect(roadAccessFeatures(line, const []), isEmpty);
  });

  // The edges `CONTRACT-GAPS.md` answers for the cutting, which no case of
  // `geo.data.road-access-stretches` states.
  group('the edges no case states', () {
    rest_schema.RoadAccessInfo stretch(int from, int to) =>
        rest_schema.RoadAccessInfo(
          from_index: from,
          to_index: to,
          values: const [rest_schema.RoadAccessRestrictionType.no],
        );

    List<Object?> cut(GeoJsonGeometry geometry, int from, int to) => [
      for (final feature in roadAccessFeatures(geometry, [stretch(from, to)]))
        feature.geometry?.toJson()['coordinates'],
    ];

    test('the lines of a collection are read at any depth', () {
      const nested = GeoJsonGeometryCollection([
        GeoJsonGeometryCollection([
          GeoJsonLineString([
            [6, 45],
            [6.01, 45],
          ]),
        ]),
        GeoJsonLineString([
          [7, 46],
          [7.01, 46],
        ]),
      ]);
      expect(cut(nested, 0, 3), [
        [
          [6, 45],
          [6.01, 45],
        ],
        [
          [7, 46],
          [7.01, 46],
        ],
      ]);
    });

    test('a range below zero is clamped to the first position, and a '
        'reversed one cuts nothing', () {
      const line = GeoJsonLineString([
        [6, 45],
        [6.01, 45],
        [6.02, 45],
      ]);
      expect(cut(line, -2, 1), [
        [
          [6, 45],
          [6.01, 45],
        ],
      ]);
      expect(cut(line, 2, 0), isEmpty);
      expect(cut(line, -3, -1), isEmpty);
    });

    test('a polygon counts no position', () {
      const collection = GeoJsonGeometryCollection([
        GeoJsonPolygon([
          [
            [0, 0],
            [1, 0],
            [1, 1],
            [0, 0],
          ],
        ]),
        GeoJsonLineString([
          [6, 45],
          [6.01, 45],
          [6.02, 45],
        ]),
      ]);
      expect(cut(collection, 0, 1), [
        [
          [6, 45],
          [6.01, 45],
        ],
      ]);
      expect(cut(const GeoJsonPolygon([]), 0, 3), isEmpty);
    });

    test('each position is kept as written, its altitude included', () {
      const line = GeoJsonLineString([
        [6, 45, 1035],
        [6.01, 45, 1102.5],
        [6.02, 45],
      ]);
      expect(cut(line, 0, 2), [
        [
          [6, 45, 1035],
          [6.01, 45, 1102.5],
          [6.02, 45],
        ],
      ]);
    });
  });
}
