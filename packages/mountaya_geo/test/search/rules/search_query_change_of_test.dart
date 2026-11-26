/// `geo.search.query` runs through `SearchEngine.setQuery`; these hold the
/// rule the engine reads each settled query by, published on its own.
library;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a query trimmed to the one settled asks nothing', () {
    expect(
      searchQueryChangeOf('mont blanc', '  mont blanc '),
      const SearchQueryUnchanged(),
    );
    expect(searchQueryChangeOf('', '   '), const SearchQueryUnchanged());
    expect(searchQueryChangeOf('', ''), const SearchQueryUnchanged());
  });

  test('a query trimmed to nothing clears a settled search', () {
    expect(searchQueryChangeOf('mont blanc', ' \t　'), const SearchQueryClear());
  });

  test('any other query asks a round for itself, trimmed', () {
    expect(
      searchQueryChangeOf('', ' Chamonix\n'),
      const SearchQueryAsk('Chamonix'),
    );
    expect(
      searchQueryChangeOf('mont blanc', 'Mont Blanc'),
      const SearchQueryAsk('Mont Blanc'),
      reason: 'letter case is part of the query',
    );
    expect(
      searchQueryChangeOf('chamonix', '\u0085chamonix'),
      const SearchQueryAsk('\u0085chamonix'),
      reason: "U+0085 is no white space ECMAScript's trim removes",
    );
  });

  test('every answer is one the family names', () {
    String describe(SearchQueryChange change) => switch (change) {
      SearchQueryAsk(:final query) => 'ask $query',
      SearchQueryClear() => 'clear',
      SearchQueryUnchanged() => 'unchanged',
    };
    expect(describe(searchQueryChangeOf('a', 'b')), 'ask b');
    expect(describe(searchQueryChangeOf('a', ' ')), 'clear');
    expect(describe(searchQueryChangeOf('a', 'a ')), 'unchanged');
    expect(const SearchQueryAsk('b'), isNot(const SearchQueryAsk('c')));
  });

  // `CONTRACT-GAPS.md`: two spellings of one text under canonical equivalence
  // are two texts, a Dart string comparing what was written.
  test('a query canonically equivalent to the one settled asks again', () {
    expect(
      searchQueryChangeOf('caf\u00e9', 'cafe\u0301'),
      const SearchQueryAsk('cafe\u0301'),
    );
    expect(
      searchQueryChangeOf('cafe\u0301', 'caf\u00e9'),
      const SearchQueryAsk('caf\u00e9'),
    );
  });
}
