import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/search/rules/highlight_ranges.dart'
    show foldedQuery;
import 'package:mountaya_geo/src/search/rules/search_section_of.dart';
import 'package:test/test.dart';

/// One result of each branch, as `geo/search-rows.json` writes them, each
/// titled with a run the query matches.
final data_schema.SearchResult _result = data_schema.SearchResult.fromJson({
  'places': {
    'places': [
      {
        'category': 'POPULATED_PLACE',
        'label': '',
        'layer': 'CITY',
        'name': 'Col de la Croix de Fer',
        'osm': {'id': '7', 'key': 'place', 'type': 'WAY', 'value': 'city'},
        'point': [6.13, 45.9],
      },
    ],
  },
  'pois': {
    'pois': [
      {
        'category': 'HUT',
        'name': 'Refuge de la Croix',
        'osm': {'id': '9', 'key': 'place', 'type': 'NODE', 'value': 'city'},
        'point': [6.5, 45.8],
        'tags': <Object?>[],
      },
    ],
  },
  'ways': {
    'ways': [
      {
        'activityCompatible': ['HIKING_AND_TRAIL'],
        'bounds': [6, 45, 7, 46],
        'coordinates': [
          [6, 45],
          [7, 46],
        ],
        'highway': 'path',
        'name': 'Sentier de la Croix',
        'osm': {'id': '3', 'key': 'place', 'type': 'WAY', 'value': 'city'},
        'point': [6.5, 45.5],
      },
    ],
  },
  'itineraries': {
    'itineraries': [
      {
        'activitySlug': 'SKI_TOURING',
        'ascent': 1450,
        'distance': 24500,
        'id': 'it-1',
        'isPrivate': false,
        'matchedField': 'NAME',
        'name': 'Tour de la Croix',
        'organizationId': 'org-1',
        'score': 1,
      },
    ],
  },
  'collections': {
    'collections': [
      {
        'count': {'itineraries': 7, 'zones': 2},
        'id': 'col-1',
        'isPrivate': true,
        'matchedField': 'NAME',
        'name': 'Croix et cols',
        'organizationId': 'org-1',
        'score': 1,
      },
    ],
  },
  'zones': {
    'zones': [
      {
        'id': 'zone-1',
        'isPrivate': true,
        'level': 'WARNING',
        'matchedField': 'NAME',
        'mode': 'AREA',
        'name': 'Couloir de la Croix',
        'organizationId': 'org-1',
        'point': [6.5, 45.5],
        'score': 1,
      },
    ],
  },
});

void main() {
  test('the rows a section builds from the query folded once are the rows '
      'each builder makes from the query', () {
    const query = 'CROIX';
    const wording = SearchWording();
    final folded = foldedQuery(query);
    final expected = <data_schema.SearchTarget, List<SearchRow?>>{
      data_schema.SearchTarget.places: [
        for (final place in _result.places?.places ?? <data_schema.Place>[])
          placeRow(place, query, wording: wording),
      ],
      data_schema.SearchTarget.pois: [
        for (final poi in _result.pois?.pois ?? <data_schema.POI>[])
          poiRow(poi, query, wording: wording),
      ],
      data_schema.SearchTarget.ways: [
        for (final way in _result.ways?.ways ?? <data_schema.Way>[])
          wayRow(way, query, wording: wording),
      ],
      data_schema.SearchTarget.itineraries: [
        for (final itinerary
            in _result.itineraries?.itineraries ??
                <data_schema.ItinerarySearchResult>[])
          itineraryRow(itinerary, query),
      ],
      data_schema.SearchTarget.collections: [
        for (final collection
            in _result.collections?.collections ??
                <data_schema.CollectionSearchResult>[])
          collectionRow(collection, query),
      ],
      data_schema.SearchTarget.zones: [
        for (final zone
            in _result.zones?.zones ?? <data_schema.ZoneSearchResult>[])
          zoneRow(zone, query),
      ],
    };

    for (final MapEntry(key: branch, value: rows) in expected.entries) {
      final section = searchSectionOf(_result, branch, folded, wording);
      expect(rows, hasLength(1), reason: '$branch');
      expect(section.rows, rows, reason: '$branch');
      expect(section.rows.single.matched, isNotEmpty, reason: '$branch');
    }
  });

  // `geo.search.live-round` fills a failed branch's section alone; this holds
  // what it holds where the API reports the branch, which `CONTRACT-GAPS.md`
  // answers as the native SDKs do: the API's code and its sentence.
  test('a branch the answer reports failed holds the API\'s code and its '
      'sentence, over the rows that came with it', () {
    final result = data_schema.SearchResult.fromJson({
      'errors': [
        {
          'code': 'BAD_GATEWAY',
          'message': 'Zones are out of reach.',
          'target': 'ZONES',
        },
      ],
      'zones': _result.zones?.toJson(),
    });
    final section = searchSectionOf(
      result,
      data_schema.SearchTarget.zones,
      foldedQuery('croix'),
      const SearchWording(),
    );
    expect(section.rows, isEmpty);
    expect(
      section.state.failure,
      const SearchBranchException(
        data_schema.SearchTarget.zones,
        code: data_schema.ErrorCode.badGateway,
        message: 'Zones are out of reach.',
      ),
    );
  });
}
