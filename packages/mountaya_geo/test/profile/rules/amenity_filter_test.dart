import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.amenity-filter` sorts the chips by the reader's names for the
/// services; the fixture's names differ in their first letter, and these cases
/// hold how two names that differ only in accents or case are collated by the
/// fold Dart reads in place of a collator (SPEC.md section 8).
void main() {
  ItineraryWaypointRow row(List<String> services) => ItineraryWaypointRow(
    key: 'row#0',
    place: ProfilePlace(
      placement: const ProfileWaypointAtDistance(id: 'row', distance: 0),
      details: WaypointDetails(
        amenities: [
          for (final service in services) rest_schema.WaypointAmenity(service),
        ],
      ),
    ),
    index: 0,
    from: 0,
    to: 0,
    metrics: const ItineraryWaypointRowMetrics(distance: 0),
  );

  /// A scope whose words for the services are [names].
  ElementsScope scope(Map<String, String> names) => scopeOf(
    ElementsScope.standard,
    ElementsScopeStatement(
      words: WordOverrides.bySection({'amenities': names}),
    ),
  );

  List<String> chips(Map<String, String> names) => [
    for (final chip in amenityFilter(
      [row(names.keys.toList())],
      const [],
      scope(names),
    ).available)
      chip,
  ];

  test('an accent sorts with its letter, never after the alphabet', () {
    expect(chips({'z': 'Zone', 'e': 'Évier', 'a': 'Abri'}), ['a', 'e', 'z']);
  });

  test(
    'a stroked letter sorts as its letter, a sharp s after the two it stands for',
    () {
      expect(chips({'b': 'Strasse', 'a': 'Straße', 'c': 'Łódź'}), [
        'c',
        'b',
        'a',
      ]);
    },
  );

  test(
    'two names that differ only in case are told apart by it, lower first',
    () {
      expect(chips({'upper': 'Eau', 'lower': 'eau'}), ['lower', 'upper']);
    },
  );

  test('two names written alike keep the order they were first offered in', () {
    expect(chips({'second': 'Eau', 'first': 'Eau'}), ['second', 'first']);
  });
}
