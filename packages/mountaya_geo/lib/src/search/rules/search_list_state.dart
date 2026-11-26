import '../contracts/search_filter.dart';
import '../contracts/search_list_state.dart';
import '../contracts/search_list_status.dart';
import '../contracts/search_snapshot.dart';

/// What a result list shows of [snapshot] under [filter]
/// (`geo.search.list-state`).
///
/// Its rows are those of the sections the filter shows, in the order they
/// render (`sectionsForFilter`), and each of those sections whose branch failed
/// has a line of its own, beside which a list offers a retry. It says nothing
/// was found only once a round has settled with none in flight, no row under
/// the filter and no failed branch under it: a failure is no empty answer, and
/// a round falling back from the visible area is still in flight. It notes the
/// fall back whenever the round fell back. Its status line announces the
/// failure, else the emptiness, else, once no round is in flight, how many rows
/// it shows, and nothing while a round runs with no failure to announce.
SearchListState searchListState(SearchSnapshot snapshot, SearchFilter filter) {
  final sections = [
    for (final section in snapshot.sections)
      if (filter.targets.contains(section.id)) section,
  ];
  final rows = [for (final section in sections) ...section.rows];
  final failed = [
    for (final section in sections)
      if (section.state.failure != null) section,
  ];
  final isNothingFound =
      snapshot.isSettled &&
      !snapshot.isSearching &&
      rows.isEmpty &&
      failed.isEmpty;
  final status = failed.isNotEmpty
      ? SearchListStatus.error
      : isNothingFound
      ? SearchListStatus.emptyTitle
      : rows.isNotEmpty && !snapshot.isSearching
      ? SearchListStatus.resultCount(rows.length)
      : null;
  return SearchListState(
    rows: rows,
    failed: failed,
    isNothingFound: isNothingFound,
    hasFallbackNote: snapshot.hasFallenBack,
    status: status,
  );
}
