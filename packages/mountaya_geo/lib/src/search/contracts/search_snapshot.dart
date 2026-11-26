import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'search_section.dart';

/// A search as a list shows it at one moment: the query its rows answer,
/// whether a round is in flight, whether a round has settled, whether the
/// round fell back from the visible area to everywhere, and its sections, in
/// the order they render.
///
/// [query] is the query trimmed as a round asks it. [isSettled] is whether a
/// round has settled with none in flight: a round confined to the visible area
/// that found nothing asks once more everywhere, and between its two passes
/// every section stands settled and empty, which is no answer yet, so a list
/// says nothing was found only once [isSettled] holds (`geo.search.broaden`,
/// `geo.search.list-state`).
///
/// Two are equal where every member is, a failed section's failure being the
/// very same failure, so an engine tells its stream only a snapshot that
/// differs.
@immutable
final class SearchSnapshot {
  /// The snapshot of [query], with its flags and its [sections].
  const SearchSnapshot({
    required this.query,
    this.isSearching = false,
    this.isSettled = false,
    this.hasFallenBack = false,
    this.sections = const [],
  });

  /// The query the rows answer, trimmed of the white space at its ends.
  final String query;

  /// Whether a round is in flight.
  final bool isSearching;

  /// Whether a round has settled and none is in flight.
  final bool isSettled;

  /// Whether the round fell back from the visible area to everywhere, having
  /// found nothing within it.
  final bool hasFallenBack;

  /// The search's sections, one per branch, in the order they render.
  final List<SearchSection> sections;

  @override
  bool operator ==(Object other) =>
      other is SearchSnapshot &&
      other.query == query &&
      other.isSearching == isSearching &&
      other.isSettled == isSettled &&
      other.hasFallenBack == hasFallenBack &&
      geoEquals(other.sections, sections);

  @override
  int get hashCode => Object.hash(
    query,
    isSearching,
    isSettled,
    hasFallenBack,
    geoHash(sections),
  );

  @override
  String toString() =>
      'SearchSnapshot(query: $query, isSearching: $isSearching, '
      'isSettled: $isSettled, hasFallenBack: $hasFallenBack, '
      'sections: $sections)';
}
