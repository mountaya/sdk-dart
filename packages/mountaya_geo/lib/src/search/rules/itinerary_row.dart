import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_itinerary_payload.dart';
import '../contracts/search_row.dart';
import '../contracts/search_row_metric.dart';
import 'highlight_ranges.dart';
import 'title_case.dart';

/// The row an [itinerary] renders as for [query] (`geo.search.rows`):
/// identified `itinerary:` then its id, titled by its name, its second line its
/// distance and ascent for the surface to state in its reader's units,
/// advertising its activity.
///
/// Picking it opens the itinerary, framed on its extent where the search
/// answered one.
///
/// `null` where it carries no id.
SearchRow? itineraryRow(
  data_schema.ItinerarySearchResult itinerary,
  String query,
) => itineraryRowFolded(itinerary, foldedQuery(query));

/// [itineraryRow] for a query a round folded once, [folded] (`foldedQuery`),
/// so every row of its answer is matched against one fold.
SearchRow? itineraryRowFolded(
  data_schema.ItinerarySearchResult itinerary,
  String folded,
) {
  final id = itinerary.id;
  if (id == null) return null;
  final title = itinerary.name ?? '';
  final activity = itinerary.activitySlug;
  return SearchRow(
    id: 'itinerary:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: SearchRowMetric(
      distance: itinerary.distance,
      ascent: itinerary.ascent,
    ),
    activities: [if (activity != null && activity.isNotEmpty) activity],
    payload: SearchItineraryPayload(
      itineraryId: id,
      bounds: boxOrNull(itinerary.bounds),
      start: placeOrNull(itinerary.start),
    ),
  );
}
