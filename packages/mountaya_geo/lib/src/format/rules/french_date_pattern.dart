/// The no-break space French sets for every space inside a date.
const String _noBreakSpace = '\u00a0';

/// The spaces a pattern's literal text may hold, each set as [_noBreakSpace]:
/// a space, a thin space and a narrow no-break space.
const Set<String> _spaces = {' ', '\u2009', '\u202f'};

/// The quote that opens and closes a pattern's literal text, written twice for
/// one apostrophe.
const String _quote = "'";

/// What the first of a month reads as beside its month in French.
const String _firstOfMonth = '1er';

/// [pattern], a date pattern as `package:intl` reads one, set in French
/// typography (`geo.format.locale-services`), which no locale service applies:
/// every space of its literal text, a thin and a narrow no-break space among
/// them, quoted or not, is a no-break space, so the date never breaks across
/// two lines, and where [firstOfMonth], the date falling on the first of its
/// month, a day written as the one field `d` beside a month written as a word,
/// `M` or `L` three letters wide or more (`MMM`, `MMMM`, the narrow `MMMMM`), is
/// the ordinal `1er`. A day written in two digits, `dd`, stays as it is, so
/// `01/01/2027` holds no ordinal, and so does a day with no month or beside a
/// month in digits, `d/MM/yy` writing `1/01/27`.
///
/// The pattern is read as `package:intl` and ICU read one: a `'` opens and
/// closes literal text, two of them stand for one apostrophe inside or outside
/// it, an ASCII letter outside it is a field, a run of one letter one field,
/// and anything else is literal text. Every field but the day is left as it
/// stands, so the locale's own fields, order, words and digits are written as
/// its data writes them. Package-scoped: the one home of the dates Geo writes
/// applies it to every French pattern.
String frenchDatePattern(String pattern, {required bool firstOfMonth}) {
  final fields = <String>[];
  final pieces = <({String text, bool field})>[];
  var index = 0;
  while (index < pattern.length) {
    final char = pattern[index];
    if (char == _quote) {
      if (index + 1 < pattern.length && pattern[index + 1] == _quote) {
        pieces.add((text: _quote, field: false));
        index += 2;
        continue;
      }
      final literal = StringBuffer();
      index += 1;
      while (index < pattern.length) {
        if (pattern[index] == _quote) {
          if (index + 1 < pattern.length && pattern[index + 1] == _quote) {
            literal.write(_quote);
            index += 2;
            continue;
          }
          index += 1;
          break;
        }
        literal.write(pattern[index]);
        index += 1;
      }
      pieces.add((text: literal.toString(), field: false));
      continue;
    }
    if (_isAsciiLetter(char)) {
      var end = index + 1;
      while (end < pattern.length && pattern[end] == char) {
        end += 1;
      }
      final field = pattern.substring(index, end);
      fields.add(field);
      pieces.add((text: field, field: true));
      index = end;
      continue;
    }
    pieces.add((text: char, field: false));
    index += 1;
  }

  // A month three letters wide or more is written as a word; one or two
  // letters write its digits.
  final withMonth = fields.any(
    (field) =>
        (field.startsWith('M') || field.startsWith('L')) && field.length >= 3,
  );
  final written = StringBuffer();
  for (final piece in pieces) {
    if (piece.field) {
      written.write(
        firstOfMonth && withMonth && piece.text == 'd'
            ? _quoted(_firstOfMonth)
            : piece.text,
      );
    } else {
      written.write(
        _literal(
          [
            for (final char in piece.text.split(''))
              _spaces.contains(char) ? _noBreakSpace : char,
          ].join(),
        ),
      );
    }
  }
  return written.toString();
}

/// [text] as a pattern's literal text: as it stands where it holds no letter
/// and no apostrophe, which a pattern reads as literal already, and quoted
/// otherwise.
String _literal(String text) =>
    text.split('').any((char) => char == _quote || _isAsciiLetter(char))
    ? _quoted(text)
    : text;

/// [text] as a pattern's literal text: quoted, each apostrophe written twice.
String _quoted(String text) =>
    '$_quote${text.replaceAll(_quote, '$_quote$_quote')}$_quote';

/// Whether [char] is an ASCII letter, which a pattern reads as a field.
bool _isAsciiLetter(String char) {
  final unit = char.codeUnitAt(0);
  return (unit >= 0x41 && unit <= 0x5a) || (unit >= 0x61 && unit <= 0x7a);
}
