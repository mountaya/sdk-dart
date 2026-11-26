import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity, nor of a
/// point carrying an altitude; these hold the answers `CONTRACT-GAPS.md` gives
/// for both.
void main() {
  test('a zone with no id is no row', () {
    expect(
      zoneRow(const data_schema.ZoneSearchResult(name: 'Réserve'), 'res'),
      isNull,
    );
  });

  test('a point carrying an altitude is read without it, and the row is still '
      'built', () {
    final row = zoneRow(
      const data_schema.ZoneSearchResult(
        id: 'zone-1',
        name: 'Réserve des Aiguilles Rouges',
        point: [6.88, 45.98, 2000],
      ),
      'res',
    );
    expect(row?.id, 'zone:zone-1');
    expect(
      row?.payload,
      isA<SearchZonePayload>().having((payload) => payload.point, 'point', [
        6.88,
        45.98,
      ]),
    );
  });
}
