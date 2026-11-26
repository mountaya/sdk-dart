import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a row is drawn in the parts its matched runs cut its title into', () {
    final row = SearchRow(
      id: 'itinerary:it-1',
      title: 'Col de la Croix de Fer',
      matched: highlightRanges('Col de la Croix de Fer', 'de'),
      payload: const SearchItineraryPayload(itineraryId: 'it-1'),
    );
    expect(row.parts, highlightParts('Col de la Croix de Fer', 'de'));
    expect(row.parts.map((part) => part.text).join(), row.title);
  });

  test('a row with no match is one unmatched part', () {
    const row = SearchRow(
      id: 'zone:zone-1',
      title: 'Couloir closure',
      payload: SearchZonePayload(zoneId: 'zone-1'),
    );
    expect(row.parts, [
      const HighlightPart(text: 'Couloir closure', match: false),
    ]);
  });

  test('two rows of the same values are equal, a list of numbers included', () {
    SearchRow row() => SearchRow(
      id: 'place:NODE:1',
      title: 'Annecy',
      matched: const [HighlightRange(start: 0, end: 3)],
      payload: SearchPlacePayload(point: [6.13, 45.9], bounds: [6, 45, 7, 46]),
    );
    expect(row(), row());
    expect(row().hashCode, row().hashCode);
  });
}
