import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_branch_exception.dart';
import '../contracts/search_row.dart';
import '../contracts/search_section.dart';
import '../contracts/search_section_state.dart';
import '../contracts/search_wording.dart';
import 'collection_row.dart';
import 'itinerary_row.dart';
import 'place_row.dart';
import 'poi_row.dart';
import 'way_row.dart';
import 'zone_row.dart';

/// The section the branch [branch] of a round fills with [result], the Data
/// API's answer to its request, its rows built for [folded], the query the
/// round asked as `foldedQuery` folds it, once for the whole round, and worded
/// by [wording] (`geo.search.live-round`, `geo.search.rows`).
///
/// An error the answer reports for the branch wins over whatever came with it:
/// the section reads it as a `SearchBranchException`, and the branches beside
/// it are left as they are. Otherwise the section is settled with a row for
/// each result of the branch's own member of the answer that renders as one,
/// in the order the answer lists them, and none where the member is absent.
SearchSection searchSectionOf(
  data_schema.SearchResult result,
  data_schema.SearchTarget branch,
  String folded,
  SearchWording wording,
) {
  for (final reported
      in result.errors ?? const <data_schema.SearchTargetError>[]) {
    if (reported.target != branch) continue;
    return SearchSection(
      id: branch,
      state: SearchSectionState.failed(
        SearchBranchException(
          branch,
          code: reported.code,
          message: reported.message,
        ),
      ),
    );
  }
  final List<SearchRow?> rows = switch (branch) {
    data_schema.SearchTarget.places => [
      for (final place in result.places?.places ?? const <data_schema.Place>[])
        placeRowFolded(place, folded, wording: wording),
    ],
    data_schema.SearchTarget.pois => [
      for (final poi in result.pois?.pois ?? const <data_schema.POI>[])
        poiRowFolded(poi, folded, wording: wording),
    ],
    data_schema.SearchTarget.ways => [
      for (final way in result.ways?.ways ?? const <data_schema.Way>[])
        wayRowFolded(way, folded, wording: wording),
    ],
    data_schema.SearchTarget.itineraries => [
      for (final itinerary
          in result.itineraries?.itineraries ??
              const <data_schema.ItinerarySearchResult>[])
        itineraryRowFolded(itinerary, folded),
    ],
    data_schema.SearchTarget.collections => [
      for (final collection
          in result.collections?.collections ??
              const <data_schema.CollectionSearchResult>[])
        collectionRowFolded(collection, folded),
    ],
    data_schema.SearchTarget.zones => [
      for (final zone
          in result.zones?.zones ?? const <data_schema.ZoneSearchResult>[])
        zoneRowFolded(zone, folded),
    ],
    _ => const [],
  };
  return SearchSection(
    id: branch,
    state: SearchSectionState.settled,
    rows: rows.nonNulls.toList(),
  );
}
