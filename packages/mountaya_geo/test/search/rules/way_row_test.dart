import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity, nor of a
/// position carrying an altitude; these hold the answers `CONTRACT-GAPS.md`
/// gives for both, a way's traced line among them.
void main() {
  test('a way with no OpenStreetMap type or no id is no row', () {
    for (final osm in [
      null,
      const data_schema.OSMRef(type: data_schema.OSMType.way),
      const data_schema.OSMRef(id: '7'),
    ]) {
      expect(
        wayRow(
          data_schema.Way(
            osm: osm,
            name: 'Sentier des Gardes',
            point: const [6.86, 45.83],
          ),
          'sen',
        ),
        isNull,
        reason: '$osm',
      );
    }
  });

  test('an anchor carrying an altitude is read without it, and the line stays '
      'as the wire traced it', () {
    const List<List<double>> traced = [
      [6.86, 45.83, 1035],
      [6.87, 45.84],
      [6.88, 45.85, 1102],
    ];
    final row = wayRow(
      const data_schema.Way(
        osm: data_schema.OSMRef(type: data_schema.OSMType.way, id: '7'),
        name: 'Sentier des Gardes',
        point: [6.86, 45.83, 1035],
        coordinates: traced,
      ),
      'sen',
    );
    expect(row?.id, 'way:WAY:7');
    expect(
      row?.payload,
      isA<SearchWayPayload>()
          .having((payload) => payload.anchor, 'anchor', [6.86, 45.83])
          .having((payload) => payload.coordinates, 'coordinates', traced),
    );
  });
}
