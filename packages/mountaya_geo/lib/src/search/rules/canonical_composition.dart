import 'canonical_combining_class.dart';
import 'canonical_decomposition.dart';

/// [text] in Unicode's canonical composition, NFC, in the version the search's
/// fold pins (`unicodeDataVersion`): canonically decomposed, then each base and
/// the marks after it that compose with it written as the one character they
/// make, so `E` and a combining acute are `É`, and a Hangul leading consonant
/// and the vowel after it are one syllable.
///
/// A mark that composes with nothing is kept beside its base, and a character
/// excluded from composition is never made. The composition is this
/// repository's own table and never a platform's, so a text composes alike on
/// every host.
String canonicalComposition(String text) {
  final codePoints = decomposedCodePoints(text.runes);
  if (codePoints.isEmpty) return text;
  final composed = <int>[codePoints.first];
  var starterAt = 0;
  var starter = codePoints.first;
  // The class of the last code point kept after the starter, 0 where the
  // starter is the last one kept; a text that opens with a mark has no starter
  // to compose with until one comes.
  var lastClass = canonicalCombiningClass(starter) == 0 ? 0 : 256;
  for (var index = 1; index < codePoints.length; index += 1) {
    final codePoint = codePoints[index];
    final codePointClass = canonicalCombiningClass(codePoint);
    final pair = _composed(starter, codePoint);
    if (pair != null && (lastClass < codePointClass || lastClass == 0)) {
      composed[starterAt] = pair;
      starter = pair;
      continue;
    }
    if (codePointClass == 0) {
      starterAt = composed.length;
      starter = codePoint;
    }
    lastClass = codePointClass;
    composed.add(codePoint);
  }
  return String.fromCharCodes(composed);
}

/// The character [first] and [second] compose into, or `null` where they
/// compose into none: a Hangul syllable from its jamo, else a primary
/// composite of the decomposition table.
int? _composed(int first, int second) {
  final leading = first - hangulLeadingBase;
  final vowel = second - hangulVowelBase;
  if (leading >= 0 &&
      leading < hangulLeadingCount &&
      vowel >= 0 &&
      vowel < hangulVowelCount) {
    return hangulSyllableBase +
        (leading * hangulVowelCount + vowel) * hangulTrailingCount;
  }
  final syllable = first - hangulSyllableBase;
  final trailing = second - hangulTrailingBase;
  if (syllable >= 0 &&
      syllable < hangulSyllableCount &&
      syllable % hangulTrailingCount == 0 &&
      trailing > 0 &&
      trailing < hangulTrailingCount) {
    return first + trailing;
  }
  return _composites[_pairKey(first, second)];
}

/// One key for the pair [first] then [second], each a code point of 21 bits.
int _pairKey(int first, int second) => first << 21 | second;

/// Every primary composite, keyed by the pair it decomposes into one level
/// deep, read once on first use: a mapping of two code points that is not
/// excluded from composition.
final Map<int, int> _composites = {
  for (final (codePoint, mapping, composes) in canonicalMappings())
    if (composes && mapping.length == 2)
      _pairKey(mapping.first, mapping.last): codePoint,
};
