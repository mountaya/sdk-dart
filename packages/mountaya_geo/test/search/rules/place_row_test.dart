import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity, nor of a
/// point carrying an altitude; these hold the answers `CONTRACT-GAPS.md` gives
/// for both, the Data API's members being nullable by selection.
void main() {
  test('a place with no OpenStreetMap type or no id is no row', () {
    for (final osm in [
      null,
      const data_schema.OSMRef(type: data_schema.OSMType.node),
      const data_schema.OSMRef(id: '1'),
    ]) {
      expect(
        placeRow(
          data_schema.Place(
            osm: osm,
            name: 'Annecy',
            point: const [6.13, 45.9],
          ),
          'ann',
        ),
        isNull,
        reason: '$osm',
      );
    }
  });

  test('a point carrying an altitude moves the map to its longitude and '
      'latitude alone, and the row is still built', () {
    final row = placeRow(
      const data_schema.Place(
        osm: data_schema.OSMRef(type: data_schema.OSMType.node, id: '1'),
        name: 'Annecy',
        point: [6.13, 45.9, 448],
      ),
      'ann',
    );
    expect(row?.id, 'place:NODE:1');
    expect(
      row?.payload,
      isA<SearchPlacePayload>().having((payload) => payload.point, 'point', [
        6.13,
        45.9,
      ]),
    );
  });
}
