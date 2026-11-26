import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity, nor of a
/// point carrying an altitude; these hold the answers `CONTRACT-GAPS.md` gives
/// for both.
void main() {
  test('a point of interest with no OpenStreetMap type or no id is no row', () {
    for (final osm in [
      null,
      const data_schema.OSMRef(type: data_schema.OSMType.node),
      const data_schema.OSMRef(id: '1'),
    ]) {
      expect(
        poiRow(
          data_schema.POI(
            osm: osm,
            name: 'Refuge du Goûter',
            point: const [6.85, 45.85],
          ),
          'ref',
        ),
        isNull,
        reason: '$osm',
      );
    }
  });

  test('a point carrying an altitude pins the longitude and latitude alone, '
      'and the row is still built', () {
    final row = poiRow(
      const data_schema.POI(
        osm: data_schema.OSMRef(type: data_schema.OSMType.node, id: '9'),
        name: 'Refuge du Goûter',
        category: data_schema.POICategory.hut,
        point: [6.85, 45.85, 3835],
      ),
      'ref',
    );
    expect(row?.id, 'poi:NODE:9');
    expect(
      row?.payload,
      isA<SearchPoiPayload>().having((payload) => payload.point, 'point', [
        6.85,
        45.85,
      ]),
    );
  });
}
