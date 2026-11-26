import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/search/rules/highlight_ranges.dart'
    show foldedQuery, highlightRangesFolded;
import 'package:test/test.dart';

void main() {
  test('a query matches without regard to case or accents', () {
    expect(highlightRanges('MONT blanc', 'mont'), [
      const HighlightRange(start: 0, end: 4),
    ]);
    expect(highlightRanges('Évian', 'evian'), [
      const HighlightRange(start: 0, end: 6),
    ]);
  });

  test('every match is found left to right and never overlapping', () {
    expect(highlightRanges('aaaa', 'aa'), [
      const HighlightRange(start: 0, end: 2),
      const HighlightRange(start: 2, end: 4),
    ]);
  });

  test('both halves of a sharp s are one run of the one letter', () {
    expect(highlightRanges('Straße', 's'), [
      const HighlightRange(start: 0, end: 1),
      const HighlightRange(start: 4, end: 5),
    ]);
  });

  test('a consonant is matched with the vowel sign on it, never alone', () {
    expect(highlightRanges('किला', 'क'), [
      const HighlightRange(start: 0, end: 2),
    ]);
  });

  test('a run may split a flag between its two regional indicators', () {
    // The flag of France then the flag of Germany: the query asks for the
    // indicators R and D, which stand across the two flags.
    expect(
      highlightRanges(
        '\u{1f1eb}\u{1f1f7}\u{1f1e9}\u{1f1ea}',
        '\u{1f1f7}\u{1f1e9}',
      ),
      [const HighlightRange(start: 2, end: 6)],
    );
  });

  // `CONTRACT-GAPS.md` asks in what index a run is stated: in UTF-16 code
  // units, the unit `String.substring` and a `TextSpan` count in.
  test('a run is stated in UTF-16 code units', () {
    const title = '\u{1f3d4} Mont Blanc';
    final runs = highlightRanges(title, 'mont');
    expect(runs, [const HighlightRange(start: 3, end: 7)]);
    expect(title.substring(runs.single.start, runs.single.end), 'Mont');
  });

  test('an unvowelled word matches no vowelled spelling of it', () {
    expect(highlightRanges('بَ', 'بِ'), isEmpty);
  });

  test('no run where either side is empty or the query folds to nothing', () {
    expect(highlightRanges('Chamonix', ''), isEmpty);
    expect(highlightRanges('', 'mont'), isEmpty);
    expect(highlightRanges('Chamonix', '́'), isEmpty);
    expect(highlightRanges('Chamonix', 'zermatt'), isEmpty);
  });

  test('a query folded once matches every title as the query does', () {
    const titles = [
      'MONT blanc',
      'Évian-les-Bains',
      'Straße',
      'Łódź',
      'İstanbul',
      'किला',
      'بَ',
      '',
      'aaaa',
    ];
    const queries = [
      'mont',
      'evian',
      'stras',
      'lodz',
      'stan',
      'क',
      'بِ',
      '',
      '\u0301',
      'aa',
    ];
    for (final query in queries) {
      final folded = foldedQuery(query);
      for (final title in titles) {
        expect(
          highlightRangesFolded(title, folded),
          highlightRanges(title, query),
          reason: '$query in $title',
        );
      }
    }
    expect(foldedQuery('Évian'), 'evian');
    expect(foldedQuery('\u0301'), isEmpty);
  });
}
