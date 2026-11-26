import '../contracts/highlight_part.dart';
import '../contracts/highlight_range.dart';
import 'highlight_ranges.dart';

/// [title] as the parts a search result draws it in once [query] is matched
/// against it (`geo.search.highlight`, `highlightRanges`): each run the query
/// matched, and each run between them, as the title writes it, in order, so
/// the parts joined are the title.
///
/// A title with no match, and an empty query, are one unmatched part holding
/// the whole title.
List<HighlightPart> highlightParts(String title, String query) =>
    partsOf(title, highlightRanges(title, query));

/// [title] cut at [ranges], sorted and disjoint, into matched and unmatched
/// parts, in order.
List<HighlightPart> partsOf(String title, List<HighlightRange> ranges) {
  if (ranges.isEmpty) return [HighlightPart(text: title, match: false)];
  final parts = <HighlightPart>[];
  var cursor = 0;
  for (final range in ranges) {
    if (range.start > cursor) {
      parts.add(
        HighlightPart(text: title.substring(cursor, range.start), match: false),
      );
    }
    parts.add(
      HighlightPart(text: title.substring(range.start, range.end), match: true),
    );
    cursor = range.end;
  }
  if (cursor < title.length) {
    parts.add(HighlightPart(text: title.substring(cursor), match: false));
  }
  return parts;
}
