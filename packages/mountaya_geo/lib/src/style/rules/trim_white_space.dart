/// [text] past the white space at its ends: the tab, the line feed, the line
/// tabulation, the form feed, the carriage return, every space separator
/// (U+0020, U+00A0, U+1680, U+2000 to U+200A, U+202F, U+205F and U+3000), the
/// line and paragraph separators U+2028 and U+2029, and the byte order mark
/// U+FEFF.
///
/// The set is written out rather than read off Dart's `String.trim`, which
/// also trims U+0085, so a value typed with a stray character at either end
/// reads the same in every SDK. It is the set ECMAScript's own trim removes.
String trimWhiteSpace(String text) {
  var start = 0;
  var end = text.length;
  while (start < end && isWhiteSpace(text.codeUnitAt(start))) {
    start += 1;
  }
  while (end > start && isWhiteSpace(text.codeUnitAt(end - 1))) {
    end -= 1;
  }
  return start == 0 && end == text.length ? text : text.substring(start, end);
}

/// Whether the UTF-16 code [unit] is white space as [trimWhiteSpace] reads it.
bool isWhiteSpace(int unit) => switch (unit) {
  0x09 || 0x0a || 0x0b || 0x0c || 0x0d || 0x20 || 0xa0 || 0x1680 => true,
  0x202f || 0x205f || 0x2028 || 0x2029 || 0x3000 || 0xfeff => true,
  _ => unit >= 0x2000 && unit <= 0x200a,
};
