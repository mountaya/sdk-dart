import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_poi_payload.dart';
import '../contracts/search_row.dart';
import '../contracts/search_wording.dart';
import 'describe_place.dart';
import 'highlight_ranges.dart';
import 'place_title.dart';
import 'title_case.dart';

/// The row a point of interest [poi] renders as for [query]
/// (`geo.search.rows`): identified `poi:` then its OpenStreetMap type and id,
/// titled by its name else its category, its second line its category, then its
/// elevation where it is meaningful and otherwise its distance from the
/// search's origin, then its city or region and country.
///
/// Its category rides to the payload, where it picks the pin.
///
/// `null` where its point names no place, or where it carries no
/// OpenStreetMap type and id.
SearchRow? poiRow(
  data_schema.POI poi,
  String query, {
  SearchWording wording = const SearchWording(),
}) => poiRowFolded(poi, foldedQuery(query), wording: wording);

/// [poiRow] for a query a round folded once, [folded] (`foldedQuery`), so
/// every row of its answer is matched against one fold.
SearchRow? poiRowFolded(
  data_schema.POI poi,
  String folded, {
  SearchWording wording = const SearchWording(),
}) {
  final point = placeOrNull(poi.point);
  final type = poi.osm?.type;
  final id = poi.osm?.id;
  if (point == null || type == null || id == null) return null;
  final title = poiTitle(poi, wording);
  return SearchRow(
    id: 'poi:$type:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: textSecondary(describePoi(poi, wording: wording)),
    payload: SearchPoiPayload(point: point, category: poi.category),
  );
}
