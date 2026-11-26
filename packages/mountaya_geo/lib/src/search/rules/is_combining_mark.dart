import 'dart:typed_data';

import 'combining_mark_table.dart';

/// Whether [codePoint] is a combining mark in the Unicode version the search's
/// fold pins (`unicodeDataVersion`): a character of general category M, a
/// nonspacing mark (an accent, an Arabic vowel), a spacing one (an Indic vowel
/// sign) or an enclosing one, each drawn on the character before it.
///
/// A letter, a digit, a joiner, an emoji, a code point the version does not
/// assign and a number that is no code point are none.
bool isCombiningMark(int codePoint) {
  final firsts = _marks.firsts;
  var low = 0;
  var high = firsts.length - 1;
  while (low <= high) {
    final middle = (low + high) >> 1;
    if (codePoint < firsts[middle]) {
      high = middle - 1;
    } else if (codePoint > _marks.lasts[middle]) {
      low = middle + 1;
    } else {
      return true;
    }
  }
  return false;
}

/// [combiningMarkTable], read once on first use into the first and the last
/// code point of each of its ranges, in order.
final ({Int32List firsts, Int32List lasts}) _marks = _readMarks();

({Int32List firsts, Int32List lasts}) _readMarks() {
  final entries = combiningMarkTable.split(' ');
  final firsts = Int32List(entries.length);
  final lasts = Int32List(entries.length);
  for (var index = 0; index < entries.length; index += 1) {
    final entry = entries[index];
    final dash = entry.indexOf('-');
    firsts[index] = int.parse(
      dash < 0 ? entry : entry.substring(0, dash),
      radix: 16,
    );
    lasts[index] = dash < 0
        ? firsts[index]
        : int.parse(entry.substring(dash + 1), radix: 16);
  }
  return (firsts: firsts, lasts: lasts);
}
