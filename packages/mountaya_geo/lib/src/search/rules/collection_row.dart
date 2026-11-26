import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../contracts/search_collection_payload.dart';
import '../contracts/search_row.dart';
import '../contracts/search_row_count.dart';
import 'highlight_ranges.dart';

/// The row a [collection] renders as for [query] (`geo.search.rows`):
/// identified `collection:` then its id, titled by its name, its second line
/// its count of itineraries for the surface to pluralise.
///
/// Picking it opens the collection with its own fields, so an editor shows them
/// at once; one with no description carries `null`, as the API sends it.
/// `null` where it carries no id.
SearchRow? collectionRow(
  data_schema.CollectionSearchResult collection,
  String query,
) => collectionRowFolded(collection, foldedQuery(query));

/// [collectionRow] for a query a round folded once, [folded]
/// (`foldedQuery`), so every row of its answer is matched against one fold.
SearchRow? collectionRowFolded(
  data_schema.CollectionSearchResult collection,
  String folded,
) {
  final id = collection.id;
  if (id == null) return null;
  final title = collection.name ?? '';
  return SearchRow(
    id: 'collection:$id',
    title: title,
    matched: highlightRangesFolded(title, folded),
    secondary: SearchRowCount(collection.count?.itineraries),
    payload: SearchCollectionPayload(
      collectionId: id,
      name: collection.name,
      description: collection.description,
      isPrivate: collection.isPrivate,
    ),
  );
}
