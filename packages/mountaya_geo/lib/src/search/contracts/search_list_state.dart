import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'search_list_status.dart';
import 'search_row.dart';
import 'search_section.dart';

/// What a result list shows of a search under a filter, before any of it is
/// worded or drawn (`geo.search.list-state`): its rows, its failed branches,
/// whether it says nothing was found, whether it notes the round fell back
/// from the visible area, and what its status line announces.
///
/// Two are equal where every member is.
@immutable
final class SearchListState {
  /// The list showing [rows] and a line for each section of [failed].
  const SearchListState({
    required this.rows,
    required this.failed,
    required this.isNothingFound,
    required this.hasFallbackNote,
    this.status,
  });

  /// The rows of the sections the filter shows, in the order they render.
  final List<SearchRow> rows;

  /// The sections under the filter whose branch failed, in the order they
  /// render, each a line of its own beside a retry.
  final List<SearchSection> failed;

  /// Whether the list says nothing was found.
  final bool isNothingFound;

  /// Whether the list notes that the round fell back from the visible area to
  /// everywhere.
  final bool hasFallbackNote;

  /// What the status line announces, or `null` where it announces nothing.
  final SearchListStatus? status;

  @override
  bool operator ==(Object other) =>
      other is SearchListState &&
      geoEquals(other.rows, rows) &&
      geoEquals(other.failed, failed) &&
      other.isNothingFound == isNothingFound &&
      other.hasFallbackNote == hasFallbackNote &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    geoHash(rows),
    geoHash(failed),
    isNothingFound,
    hasFallbackNote,
    status,
  );

  @override
  String toString() =>
      'SearchListState(rows: ${rows.map((row) => row.title).toList()}, '
      'failed: ${failed.map((section) => section.id).toList()}, '
      'isNothingFound: $isNothingFound, hasFallbackNote: $hasFallbackNote, '
      'status: $status)';
}
