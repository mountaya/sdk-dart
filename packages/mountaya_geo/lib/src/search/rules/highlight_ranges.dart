import '../contracts/highlight_range.dart';
import 'fold_for_search.dart';

/// Every run of [title] that [query] matches without regard to case or
/// accents, left to right and never overlapping, each a range of UTF-16 code
/// unit indexes into [title] as written (`geo.search.highlight`).
///
/// Both are folded alike, one segment at a time: a code point with its
/// combining marks and what composes with it, lowercased, stripped of the
/// accents a canonical decomposition leaves (U+0300 to U+036F), recomposed, a
/// final sigma read as a sigma, a sharp s as `ss` and a Latin letter with a
/// stroke (đ, ħ, ł, ø, ŧ, small or capital) as the letter under the stroke, on
/// either side: `evian` matches `Évian`, `strasse` matches `Straße` and `lodz`
/// matches `Łódź`. A match is found in the folded title and mapped back onto
/// whole segments of the title as written, so a fold that changes a string's
/// length never moves the emphasis (`stan` in `İstanbul` is `stan`), and a run
/// takes a sharp s whole (`stras` in `Straße` is `Straß`). Two matches inside
/// one segment's fold are one run.
///
/// A run is made of code points with their marks and never of extended
/// grapheme clusters, so it may end inside an emoji sequence, between the two
/// regional indicators of a flag or inside an Indic conjunct. A mark that is
/// no accent (an Arabic vowel, a Hebrew point) is kept, so an unvowelled word
/// matches no vowelled spelling of it. None for an empty title, an empty
/// query, or a query that folds to nothing, such as a lone accent.
List<HighlightRange> highlightRanges(String title, String query) =>
    title.isEmpty ? const [] : highlightRangesFolded(title, foldedQuery(query));

/// [query] folded for matching, as [highlightRanges] folds it: what a search
/// round folds once and matches every row's title against
/// (`highlightRangesFolded`).
///
/// Empty for an empty query and for one that folds to nothing.
String foldedQuery(String query) => foldForSearch(query).text;

/// Every run of [title] that [needle], a query already folded by
/// [foldedQuery], matches, as [highlightRanges] answers for that query: none
/// for an empty title or an empty needle.
List<HighlightRange> highlightRangesFolded(String title, String needle) {
  if (title.isEmpty || needle.isEmpty) return const [];
  final haystack = foldForSearch(title);
  final ranges = <HighlightRange>[];
  var from = 0;
  while (from <= haystack.text.length - needle.length) {
    final at = haystack.text.indexOf(needle, from);
    if (at < 0) break;
    final start = haystack.starts[at];
    final end = haystack.ends[at + needle.length - 1];
    if (ranges.isNotEmpty && start < ranges.last.end) {
      final previous = ranges.removeLast();
      ranges.add(
        HighlightRange(
          start: previous.start,
          end: end > previous.end ? end : previous.end,
        ),
      );
    } else {
      ranges.add(HighlightRange(start: start, end: end));
    }
    from = at + needle.length;
  }
  return ranges;
}
