import 'canonical_combining_class.dart';
import 'canonical_decomposition_table.dart';

/// The first Hangul syllable, `가`.
const int hangulSyllableBase = 0xac00;

/// The first leading consonant jamo, `ᄀ`.
const int hangulLeadingBase = 0x1100;

/// The first vowel jamo, `ᅡ`.
const int hangulVowelBase = 0x1161;

/// The code point before the first trailing consonant jamo, so a syllable with
/// no trailing consonant counts 0 of them.
const int hangulTrailingBase = 0x11a7;

/// The leading consonants a Hangul syllable may start with.
const int hangulLeadingCount = 19;

/// The vowels a Hangul syllable may hold.
const int hangulVowelCount = 21;

/// The trailing consonants a Hangul syllable may end with, none counted.
const int hangulTrailingCount = 28;

/// The Hangul syllables Unicode encodes, one per leading consonant, vowel and
/// trailing consonant or none.
const int hangulSyllableCount =
    hangulLeadingCount * hangulVowelCount * hangulTrailingCount;

/// [text] in Unicode's canonical decomposition, NFD, in the version the
/// search's fold pins (`unicodeDataVersion`): each composed character written
/// as its base and its combining marks, and every run of marks in canonical
/// order, so `É` is `E` and a combining acute.
///
/// The decomposition is this repository's own table and never a platform's, so
/// a text decomposes alike on every host. A lone surrogate is kept as it is.
String canonicalDecomposition(String text) =>
    String.fromCharCodes(decomposedCodePoints(text.runes));

/// The code points of [codePoints] in canonical decomposition: each one
/// replaced by its full canonical decomposition, a Hangul syllable by its
/// jamo, then each run of combining marks put in canonical order, stably by
/// combining class.
List<int> decomposedCodePoints(Iterable<int> codePoints) {
  final decomposed = <int>[];
  for (final codePoint in codePoints) {
    final syllable = codePoint - hangulSyllableBase;
    if (syllable >= 0 && syllable < hangulSyllableCount) {
      final vowels = hangulVowelCount * hangulTrailingCount;
      decomposed
        ..add(hangulLeadingBase + syllable ~/ vowels)
        ..add(hangulVowelBase + (syllable % vowels) ~/ hangulTrailingCount);
      final trailing = syllable % hangulTrailingCount;
      if (trailing != 0) decomposed.add(hangulTrailingBase + trailing);
      continue;
    }
    if (_decompositions[codePoint] case final mapping?) {
      decomposed.addAll(mapping);
    } else {
      decomposed.add(codePoint);
    }
  }
  _orderMarks(decomposed);
  return decomposed;
}

/// Puts each run of combining marks of [codePoints] in canonical order, in
/// place: a mark of a lower combining class before one of a higher, two of
/// one class as they were written.
void _orderMarks(List<int> codePoints) {
  for (var index = 1; index < codePoints.length; index += 1) {
    final mark = codePoints[index];
    final markClass = canonicalCombiningClass(mark);
    if (markClass == 0) continue;
    var at = index;
    while (at > 0) {
      final before = canonicalCombiningClass(codePoints[at - 1]);
      if (before <= markClass) break;
      codePoints[at] = codePoints[at - 1];
      at -= 1;
    }
    codePoints[at] = mark;
  }
}

/// Each decomposition of [canonicalDecompositionTable] followed to its end,
/// read once on first use.
final Map<int, List<int>> _decompositions = _readDecompositions();

Map<int, List<int>> _readDecompositions() {
  final mappings = <int, List<int>>{
    for (final (codePoint, mapping, _) in canonicalMappings())
      codePoint: mapping,
  };
  List<int> full(int codePoint) {
    final mapping = mappings[codePoint];
    if (mapping == null) return [codePoint];
    return [for (final part in mapping) ...full(part)];
  }

  return {for (final codePoint in mappings.keys) codePoint: full(codePoint)};
}

/// Every mapping of [canonicalDecompositionTable], one level deep: the code
/// point, what it decomposes into, and whether it composes again.
Iterable<(int, List<int>, bool)> canonicalMappings() sync* {
  for (final entry in canonicalDecompositionTable.split(' ')) {
    var mark = entry.indexOf('>');
    final composes = mark >= 0;
    if (!composes) mark = entry.indexOf('!');
    yield (
      int.parse(entry.substring(0, mark), radix: 16),
      [
        for (final part in entry.substring(mark + 1).split(','))
          int.parse(part, radix: 16),
      ],
      composes,
    );
  }
}
