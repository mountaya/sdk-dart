import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_row.dart';
import '../contracts/search_zone_payload.dart';
import 'highlight_ranges.dart';
import 'title_case.dart';

/// The row a [zone] renders as for [query] (`geo.search.rows`): identified
/// `zone:` then its id, titled by its name, its second line its own description
/// where it has one.
///
/// Picking it opens the zone, at its anchor and framed on its extent where the
/// search answered them.
///
/// `null` where it carries no id.
SearchRow? zoneRow(data_schema.ZoneSearchResult zone, String query) =>
    zoneRowFolded(zone, foldedQuery(query));

/// [zoneRow] for a query a round folded once, [folded] (`foldedQuery`), so
/// every row of its answer is matched against one fold.
SearchRow? zoneRowFolded(data_schema.ZoneSearchResult zone, String folded) {
  final id = zone.id;
  if (id == null) return null;
  final title = zone.name ?? '';
  return SearchRow(
    id: 'zone:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: textSecondary(zone.description),
    payload: SearchZonePayload(
      zoneId: id,
      point: placeOrNull(zone.point),
      bounds: boxOrNull(zone.bounds),
    ),
  );
}
