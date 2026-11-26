import 'package:mountaya_geo/src/search/rules/canonical_composition.dart';
import 'package:mountaya_geo/src/search/rules/canonical_decomposition.dart';
import 'package:mountaya_geo/src/search/rules/fold_for_search.dart';
import 'package:mountaya_geo/src/search/rules/is_combining_mark.dart';
import 'package:test/test.dart';

/// [value] folded as the fold read it while every code point at or above
/// U+0300 that is no combining mark was joined by composing: one that joins
/// the segment before it where composing the two writes another text than
/// composing each on its own.
({String text, List<int> starts, List<int> ends}) _composedFold(String value) {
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
    var codePoint = value.codeUnitAt(index);
    if (codePoint >= 0xd800 &&
        codePoint <= 0xdbff &&
        index + 1 < value.length) {
      final low = value.codeUnitAt(index + 1);
      if (low >= 0xdc00 && low <= 0xdfff) {
        codePoint = ((codePoint - 0xd800) << 10) + (low - 0xdc00) + 0x10000;
      }
    }
    final width = codePoint > 0xffff ? 2 : 1;
    if (index > start) {
      final segment = value.substring(start, index);
      final point = value.substring(index, index + width);
      final joins =
          codePoint >= 0x300 &&
          (isCombiningMark(codePoint) ||
              canonicalComposition(segment + point) !=
                  canonicalComposition(segment) + canonicalComposition(point));
      if (!joins) close(index);
    }
    index += width;
  }
  if (index > start) close(index);
  return (text: text.toString(), starts: starts, ends: ends);
}

void main() {
  test('a segment is lowercased and stripped of its accents', () {
    expect(foldForSearch('Évian').text, 'evian');
    expect(foldForSearch('Évian').text, 'evian');
    expect(foldForSearch('Đà Nẵng').text, 'da nang');
    expect(foldForSearch('ΟΔΟΣ').text, 'οδοσ');
    expect(foldForSearch('οδος').text, 'οδοσ');
  });

  test('a sharp s and a stroke letter read as the letters a reader types', () {
    expect(foldForSearch('Straße').text, 'strasse');
    expect(foldForSearch('STRAẞE').text, 'strasse');
    expect(foldForSearch('Łódź').text, 'lodz');
    expect(foldForSearch('Tromsø').text, 'tromso');
    expect(foldForSearch('ĦĐŦ').text, 'hdt');
  });

  test('each folded unit maps back to its whole segment', () {
    final folded = foldForSearch('Straße');
    expect(folded.starts, [0, 1, 2, 3, 4, 4, 5]);
    expect(folded.ends, [1, 2, 3, 4, 5, 5, 6]);
    final accent = foldForSearch('Év');
    expect(accent.starts, [0, 2]);
    expect(accent.ends, [2, 3]);
  });

  test('a mark that is no accent is kept, and a composing letter joins', () {
    expect(foldForSearch('بَ').text, 'بَ');
    final hangul = foldForSearch('가');
    expect(hangul.text, '가');
    expect(hangul.starts, [0]);
    expect(hangul.ends, [2]);
    // A code point beyond the basic plane is one code point of two units.
    final emoji = foldForSearch('\u{1f600}');
    expect(emoji.starts, [0, 0]);
    expect(emoji.ends, [2, 2]);
  });

  test('an ASCII character is only lowercased', () {
    expect(foldSegment('A'), 'a');
    expect(foldForSearch('').text, '');
  });

  // `CONTRACT-GAPS.md` asks what a lone surrogate is: a Dart `String` holds
  // one, and it is a segment of its own, folded as itself, as in `sdk-kotlin`.
  test('a lone surrogate is a segment of its own, folded as itself', () {
    for (final surrogate in ['\ud800', '\udc00']) {
      final folded = foldForSearch('A$surrogate\u0301B');
      // The acute after it is a mark, which joins the surrogate's segment and
      // is dropped from it as an accent.
      expect(folded.text, 'a${surrogate}b');
      expect(folded.starts, [0, 1, 3]);
      expect(folded.ends, [1, 3, 4]);
      expect(foldSegment(surrogate), surrogate);
    }
  });

  test('the join test read from the tables segments every text as composing '
      'each pair did', () {
    final codePoints = <int>{
      for (var codePoint = 0x2f0; codePoint < 0x2000; codePoint += 1) codePoint,
      for (var codePoint = 0x3000; codePoint < 0x3100; codePoint += 1)
        codePoint,
      for (var codePoint = 0xac00; codePoint < 0xac40; codePoint += 1)
        codePoint,
      for (var codePoint = 0x16d40; codePoint < 0x16d80; codePoint += 1)
        codePoint,
      for (final (codePoint, mapping, _) in canonicalMappings()) ...[
        codePoint,
        ...mapping,
      ],
      0x1f600,
      0x1f1eb,
    }..removeWhere((codePoint) => codePoint >= 0xd800 && codePoint <= 0xdfff);
    const before = [
      'a',
      'e\u0301',
      '\u1100',
      '\uac00',
      '\uac01',
      '\u0915',
      '\u0995',
      '\u{16d63}',
      '\u{16d67}',
      '\u0301',
      ' ',
    ];
    var compared = 0;
    for (final prefix in before) {
      for (final codePoint in codePoints) {
        final value = '$prefix${String.fromCharCode(codePoint)}z';
        final folded = foldForSearch(value);
        final composed = _composedFold(value);
        expect(folded.text, composed.text, reason: value.runes.toString());
        expect(folded.starts, composed.starts, reason: value.runes.toString());
        expect(folded.ends, composed.ends, reason: value.runes.toString());
        compared += 1;
      }
    }
    expect(compared, greaterThan(50000));
  });
}
