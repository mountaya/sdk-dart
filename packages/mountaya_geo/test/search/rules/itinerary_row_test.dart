import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity, nor of a
/// start carrying an altitude; these hold the answers `CONTRACT-GAPS.md` gives
/// for both.
void main() {
  test('an itinerary with no id is no row', () {
    expect(
      itineraryRow(
        const data_schema.ItinerarySearchResult(name: 'Tour du Mont Blanc'),
        'tour',
      ),
      isNull,
    );
  });

  test('a start carrying an altitude is read without it, and the row is '
      'still built', () {
    final row = itineraryRow(
      const data_schema.ItinerarySearchResult(
        id: 'it-1',
        name: 'Tour du Mont Blanc',
        start: [6.86, 45.83, 1035],
      ),
      'tour',
    );
    expect(row?.id, 'itinerary:it-1');
    expect(
      row?.payload,
      isA<SearchItineraryPayload>().having(
        (payload) => payload.start,
        'start',
        [6.86, 45.83],
      ),
    );
  });
}
