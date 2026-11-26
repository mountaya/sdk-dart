import 'package:meta/meta.dart';

/// What a query a reader typed asks of a search, after the query it last
/// settled on (`geo.search.query`): a round for the query as it is asked, a
/// search cleared, or nothing.
///
/// A closed family, so a `switch` over it names every answer
/// `searchQueryChangeOf` gives.
@immutable
sealed class SearchQueryChange {
  const SearchQueryChange();
}

/// A round to ask, for [query], the typed query trimmed of the white space at
/// its ends.
final class SearchQueryAsk extends SearchQueryChange {
  /// A round for [query].
  const SearchQueryAsk(this.query);

  /// The query the round sends, which is the round's identity and the query
  /// settled next.
  final String query;

  @override
  bool operator ==(Object other) =>
      other is SearchQueryAsk && other.query == query;

  @override
  int get hashCode => query.hashCode;

  @override
  String toString() => 'SearchQueryAsk($query)';
}

/// An empty search, settled with nothing asked: the query trims to nothing.
final class SearchQueryClear extends SearchQueryChange {
  /// The clearing of a search.
  const SearchQueryClear();

  @override
  bool operator ==(Object other) => other is SearchQueryClear;

  @override
  int get hashCode => (SearchQueryClear).hashCode;

  @override
  String toString() => 'SearchQueryClear';
}

/// Nothing asked: the query trims to the one already settled.
final class SearchQueryUnchanged extends SearchQueryChange {
  /// A query that asks nothing.
  const SearchQueryUnchanged();

  @override
  bool operator ==(Object other) => other is SearchQueryUnchanged;

  @override
  int get hashCode => (SearchQueryUnchanged).hashCode;

  @override
  String toString() => 'SearchQueryUnchanged';
}
