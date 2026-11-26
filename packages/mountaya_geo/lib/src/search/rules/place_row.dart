import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_place_payload.dart';
import '../contracts/search_row.dart';
import '../contracts/search_wording.dart';
import 'describe_place.dart';
import 'highlight_ranges.dart';
import 'place_title.dart';
import 'title_case.dart';

/// The row a geocoded [place] renders as for [query], the query the round asked
/// (`geo.search.rows`): identified `place:` then its OpenStreetMap type and id,
/// titled by its name (else its address label, else its category), emphasising
/// what [query] matched, worded by [wording], its second line its category,
/// region and country.
///
/// Picking it moves the camera to its point and frames its bounds.
///
/// `null`, no row, where its point names no place, since picking it would go
/// nowhere, and where it carries no OpenStreetMap type and id, since a row with
/// no identity cannot be keyed.
SearchRow? placeRow(
  data_schema.Place place,
  String query, {
  SearchWording wording = const SearchWording(),
}) => placeRowFolded(place, foldedQuery(query), wording: wording);

/// [placeRow] for a query a round folded once, [folded] (`foldedQuery`), so
/// every row of its answer is matched against one fold.
SearchRow? placeRowFolded(
  data_schema.Place place,
  String folded, {
  SearchWording wording = const SearchWording(),
}) {
  final point = placeOrNull(place.point);
  final type = place.osm?.type;
  final id = place.osm?.id;
  if (point == null || type == null || id == null) return null;
  final title = placeTitle(place, wording);
  return SearchRow(
    id: 'place:$type:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: textSecondary(describePlace(place, wording: wording)),
    payload: SearchPlacePayload(point: point, bounds: boxOrNull(place.bounds)),
  );
}
