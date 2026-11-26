import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../geodesy/rules/geo_equals.dart';
import '../rules/highlight_parts.dart';
import 'highlight_part.dart';
import 'highlight_range.dart';
import 'search_row_payload.dart';
import 'search_row_secondary.dart';

/// One search result as a list renders it, whatever section it came from
/// (`geo.search.rows`).
///
/// [id] is the entity's kind and its own identity (`place:`, `poi:` and `way:`
/// then the OpenStreetMap type and id; `itinerary:`, `collection:` and `zone:`
/// then the id), never a position in a list, so a list keyed by it keeps its
/// rows as a slower section lands. [matched] are the runs of [title] the query
/// emphasises, empty where it matched none, and [parts] the title cut at them;
/// [activities] are the activities the row advertises, empty where it
/// advertises none.
///
/// Two are equal where every member is.
@immutable
final class SearchRow {
  /// A row identified by [id], titled [title], emphasising [matched], with its
  /// [secondary] line, its [activities] and what picking it hands back,
  /// [payload].
  const SearchRow({
    required this.id,
    required this.title,
    required this.payload,
    this.matched = const [],
    this.secondary,
    this.activities = const [],
  });

  /// The row's identity: its kind, then the entity's own.
  final String id;

  /// What the row is called.
  final String title;

  /// The runs of the title the query matched, left to right and never
  /// overlapping.
  final List<HighlightRange> matched;

  /// The second line, or `null` for a row that is its title alone.
  final SearchRowSecondary? secondary;

  /// The activities the row advertises, as glyphs beside it.
  final List<data_schema.ActivitySlug> activities;

  /// What picking the row hands back.
  final SearchRowPayload payload;

  /// The title as the parts a row draws it in, each run [matched] holds and
  /// each run between them, in order, so the parts joined are the title.
  List<HighlightPart> get parts => partsOf(title, matched);

  @override
  bool operator ==(Object other) =>
      other is SearchRow &&
      other.id == id &&
      other.title == title &&
      geoEquals(other.matched, matched) &&
      other.secondary == secondary &&
      geoEquals(other.activities, activities) &&
      other.payload == payload;

  @override
  int get hashCode => Object.hash(id, payload);

  @override
  String toString() =>
      'SearchRow($id, "$title", matched: $matched, secondary: $secondary, '
      'payload: $payload)';
}
