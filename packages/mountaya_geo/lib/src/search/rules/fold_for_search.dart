import '../../style/rules/ascii_lowercase.dart';
import 'canonical_combining_class.dart';
import 'canonical_composition.dart';
import 'canonical_decomposition.dart';
import 'is_combining_mark.dart';

/// The first code point that can belong to the one before it.
///
/// Below it there is no combining mark and nothing that composes with a letter
/// before it, so a segment starts there without asking the tables.
const int _firstJoiningCodePoint = 0x300;

/// The first of the combining diacritical marks a fold drops, the accents a
/// decomposition leaves after a letter.
const int _firstAccent = 0x300;

/// The last of the combining diacritical marks a fold drops.
const int _lastAccent = 0x36f;

/// The small final sigma, read as the sigma it is.
const int _finalSigma = 0x3c2;

/// The small sigma.
const int _sigma = 0x3c3;

/// The letters a fold reads as the plain letters a reader types for them, which
/// neither lowercasing nor a decomposition says: a sharp s stands for two
/// letters, and a stroke is no combining mark, so `ł` keeps its stroke where a
/// reader typed `l`.
///
/// Keyed small, since a segment is lowercased first.
const Map<int, String> _typedLetters = {
  0xdf: 'ss',
  0x111: 'd',
  0x127: 'h',
  0x142: 'l',
  0xf8: 'o',
  0x167: 't',
};

/// [segment], a code point with every code point joined to it, folded for
/// matching (`geo.search.highlight`): lowercased, decomposed, stripped of the
/// combining diacritical marks U+0300 to U+036F, recomposed, a final sigma read
/// as a sigma, and a sharp s and a Latin letter with a stroke read as the
/// letters a reader types.
///
/// One ASCII character is only lowercased.
///
/// The decomposition and the composition read the Unicode version the
/// repository pins (`unicodeDataVersion`), and the lowercasing is Dart's own,
/// the same on every host.
String foldSegment(String segment) {
  if (segment.length == 1 && segment.codeUnitAt(0) < 0x80) {
    return asciiLowercase(segment);
  }
  final stripped = [
    for (final codePoint in canonicalDecomposition(segment.toLowerCase()).runes)
      if (codePoint < _firstAccent || codePoint > _lastAccent) codePoint,
  ];
  final folded = StringBuffer();
  for (final codePoint in canonicalComposition(
    String.fromCharCodes(stripped),
  ).runes) {
    if (codePoint == _finalSigma) {
      folded.writeCharCode(_sigma);
    } else if (_typedLetters[codePoint] case final letters?) {
      folded.write(letters);
    } else {
      folded.writeCharCode(codePoint);
    }
  }
  return folded.toString();
}

/// [value] folded one segment at a time (`foldSegment`), with, for each UTF-16
/// code unit of the folded text, where the segment it came from starts and
/// ends in [value] as written.
///
/// A segment is a code point and every code point after it that joins it: a
/// combining mark of any kind, and a letter that composes with the segment
/// under canonical composition, as a Hangul vowel completes the jamo before
/// it. Every unit maps back to its whole segment, so no run of the title ends
/// inside one. A segment is never an extended grapheme cluster: a cluster
/// joins an emoji sequence and the two regional indicators of a flag, which
/// the contract says a run may split.
({String text, List<int> starts, List<int> ends}) foldForSearch(String value) {
  final text = StringBuffer();
  final starts = <int>[];
  final ends = <int>[];
  var start = 0;

  void close(int end) {
    final folded = foldSegment(value.substring(start, end));
    for (var unit = 0; unit < folded.length; unit += 1) {
      starts.add(start);
      ends.add(end);
    }
    text.write(folded);
    start = end;
  }

  var index = 0;
  while (index < value.length) {
    final codePoint = _codePointAt(value, index);
    final width = codePoint > 0xffff ? 2 : 1;
    if (index > start &&
        (codePoint < _firstJoiningCodePoint ||
            !_joinsSegment(
              value.substring(start, index),
              value.substring(index, index + width),
              codePoint,
            ))) {
      close(index);
    }
    index += width;
  }
  if (index > start) close(index);
  return (text: text.toString(), starts: starts, ends: ends);
}

/// Whether [point], the code point [codePoint], belongs to [segment] rather
/// than starting one of its own: it is a combining mark, or composing the two
/// writes another text than composing each on its own.
///
/// The composition is compared only for a code point the tables say may
/// compose with one before it (`_mayComposeAfter`), a Hangul vowel after its
/// consonant among them. Any other one composes with nothing before it, so
/// composing the two writes each composed on its own, and it starts a segment
/// with no composition run: a canonical decomposition that begins with a code
/// point of class 0 is never reordered past it, and that code point composes
/// with the segment's last only where it is the second of a primary composite
/// or a Hangul jamo that completes a syllable.
bool _joinsSegment(String segment, String point, int codePoint) =>
    isCombiningMark(codePoint) ||
    (_mayComposeAfter(codePoint) &&
        canonicalComposition(segment + point) !=
            canonicalComposition(segment) + canonicalComposition(point));

/// Whether [codePoint] may compose with a code point before it: it is of a
/// combining class other than 0, or its canonical decomposition begins with
/// one that is, or with the second of a primary composite, a Hangul vowel or
/// trailing consonant among them.
bool _mayComposeAfter(int codePoint) =>
    canonicalCombiningClass(codePoint) != 0 ||
    _composingAfter.contains(codePoint);

/// Every code point that is the second of a primary composite, a Hangul vowel
/// or trailing consonant included, or whose canonical decomposition begins
/// with one or with a code point of a combining class other than 0, read once
/// on first use from the decomposition and combining class tables.
final Set<int> _composingAfter = _readComposingAfter();

Set<int> _readComposingAfter() {
  final seconds = <int>{
    for (final (_, mapping, composes) in canonicalMappings())
      if (composes && mapping.length == 2) mapping.last,
    for (var vowel = 0; vowel < hangulVowelCount; vowel += 1)
      hangulVowelBase + vowel,
    for (var trailing = 1; trailing < hangulTrailingCount; trailing += 1)
      hangulTrailingBase + trailing,
  };
  bool composes(int head) =>
      canonicalCombiningClass(head) != 0 || seconds.contains(head);
  return {
    ...seconds,
    for (final (codePoint, _, _) in canonicalMappings())
      if (composes(decomposedCodePoints([codePoint]).first)) codePoint,
  };
}

/// The code point at [index] of [value]: a surrogate pair read as one, a lone
/// surrogate as itself.
int _codePointAt(String value, int index) {
  final high = value.codeUnitAt(index);
  if (high >= 0xd800 && high <= 0xdbff && index + 1 < value.length) {
    final low = value.codeUnitAt(index + 1);
    if (low >= 0xdc00 && low <= 0xdfff) {
      return ((high - 0xd800) << 10) + (low - 0xdc00) + 0x10000;
    }
  }
  return high;
}
