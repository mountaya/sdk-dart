import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_row.dart';
import '../contracts/search_way_payload.dart';
import '../contracts/search_wording.dart';
import 'describe_place.dart';
import 'highlight_ranges.dart';
import 'place_title.dart';
import 'title_case.dart';

/// The row a named [way] renders as for [query] (`geo.search.rows`): identified
/// `way:` then its OpenStreetMap type and id, titled by its name else its
/// `highway` tag, its second line its tag, its grade or surface, its city or
/// region and country, and advertising the activities it suits.
///
/// Picking it moves the camera to its anchor, frames its bounds and traces its
/// line where the search verified one.
///
/// `null` where its point names no place, or where it carries no
/// OpenStreetMap type and id.
SearchRow? wayRow(
  data_schema.Way way,
  String query, {
  SearchWording wording = const SearchWording(),
}) => wayRowFolded(way, foldedQuery(query), wording: wording);

/// [wayRow] for a query a round folded once, [folded] (`foldedQuery`), so
/// every row of its answer is matched against one fold.
SearchRow? wayRowFolded(
  data_schema.Way way,
  String folded, {
  SearchWording wording = const SearchWording(),
}) {
  final anchor = placeOrNull(way.point);
  final type = way.osm?.type;
  final id = way.osm?.id;
  if (anchor == null || type == null || id == null) return null;
  final title = wayTitle(way, wording);
  return SearchRow(
    id: 'way:$type:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: textSecondary(describeWay(way, wording: wording)),
    activities: way.activityCompatible ?? const [],
    payload: SearchWayPayload(
      anchor: anchor,
      bounds: boxOrNull(way.bounds),
      coordinates: way.coordinates,
    ),
  );
}
