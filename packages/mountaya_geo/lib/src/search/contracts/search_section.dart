import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'search_row.dart';
import 'search_section_state.dart';

/// One section of a search: the branch it answers, how it stands, and its
/// rows, in the order the branch answered them (`geo.search.section-order`).
///
/// Its [id] is its branch, so a list keyed by it keeps its sections in place
/// as the branches land. Two are equal where every member is, a failure being
/// the very same failure.
@immutable
final class SearchSection {
  /// The section of the branch [id], standing as [state], holding [rows].
  const SearchSection({
    required this.id,
    required this.state,
    this.rows = const [],
  });

  /// The branch the section answers.
  final data_schema.SearchTarget id;

  /// How the section stands.
  final SearchSectionState state;

  /// The section's rows, none while it loads or where it failed.
  final List<SearchRow> rows;

  @override
  bool operator ==(Object other) =>
      other is SearchSection &&
      other.id == id &&
      other.state == state &&
      geoEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(id, state, geoHash(rows));

  @override
  String toString() =>
      'SearchSection($id, $state, rows: ${rows.map((row) => row.title).toList()})';
}
