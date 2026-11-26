import '../../style/rules/trim_white_space.dart';
import '../contracts/search_query_change.dart';

/// What [typed], the query in a search box once the reader's typing settles,
/// asks of a search whose last settled query is [settled], the empty string
/// before any (`geo.search.query`).
///
/// It asks one of three things:
///
/// - [SearchQueryUnchanged] where [typed], trimmed of the white space at its
///   ends, is [settled]: white space typed around a settled query asks
///   nothing, nor does an empty box before any query;
/// - [SearchQueryClear] where it trims to nothing: the search settles empty,
///   so the same query typed again after it asks again;
/// - [SearchQueryAsk] otherwise, for the trimmed query, which is the round's
///   identity and the query settled next.
///
/// Letter case is part of the query: `Mont Blanc` asks again after
/// `mont blanc`. The white space is the set ECMAScript's trim removes
/// ([trimWhiteSpace]), in every SDK.
SearchQueryChange searchQueryChangeOf(String settled, String typed) {
  final query = trimWhiteSpace(typed);
  if (query == settled) return const SearchQueryUnchanged();
  if (query.isEmpty) return const SearchQueryClear();
  return SearchQueryAsk(query);
}
