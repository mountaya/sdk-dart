import '../../style/rules/trim_white_space.dart';

/// The letter that opens a decimal literal's exponent, in either case.
final RegExp _exponentMark = RegExp('[eE]');

/// [text] read as a number the way ECMAScript's `Number` reads a string, so a
/// value an author typed reads as one number in every SDK
/// (`geo.profile.waypoint-property-value`).
///
/// The white space at its ends, as `trimWhiteSpace` reads it, is left out;
/// the empty text is 0; a decimal literal, signed or not, with a fraction and
/// an exponent or not, `.5` and `5.` included, is its value; `Infinity`,
/// signed or not, is an infinity; an unsigned `0x`, `0o` or `0b` literal is
/// the whole number its digits state in base 16, 8 or 2; and anything else,
/// `1_000`, `0x1p3`, `nan` and `inf` among them, is `NaN`. A digit is an ASCII
/// digit, never another script's.
double readNumber(String text) {
  final trimmed = trimWhiteSpace(text);
  if (trimmed.isEmpty) return 0;
  final prefixed = _prefixedInteger(trimmed);
  if (prefixed != null) return prefixed;
  var body = trimmed;
  var sign = 1.0;
  final first = body.codeUnitAt(0);
  if (first == 0x2b || first == 0x2d) {
    sign = first == 0x2d ? -1.0 : 1.0;
    body = body.substring(1);
  }
  if (body == 'Infinity') return sign * double.infinity;
  if (!_isDecimalLiteral(body)) return double.nan;
  // Dart reads neither a bare leading nor a bare trailing decimal point, so
  // each is given the zero ECMAScript reads there.
  final exponent = body.indexOf(_exponentMark);
  var mantissa = exponent < 0 ? body : body.substring(0, exponent);
  final rest = exponent < 0 ? '' : body.substring(exponent);
  if (mantissa.startsWith('.')) mantissa = '0$mantissa';
  if (mantissa.endsWith('.')) mantissa = '${mantissa}0';
  return sign * double.parse('$mantissa$rest');
}

/// The value of an unsigned `0x`, `0o` or `0b` literal, `null` for any other
/// text.
double? _prefixedInteger(String text) {
  if (text.length <= 2 || text.codeUnitAt(0) != 0x30) return null;
  final base = switch (text.codeUnitAt(1)) {
    0x78 || 0x58 => 16,
    0x6f || 0x4f => 8,
    0x62 || 0x42 => 2,
    _ => null,
  };
  if (base == null) return null;
  var value = 0.0;
  for (final unit in text.substring(2).codeUnits) {
    final digit = _hexDigitValue(unit);
    if (digit == null || digit >= base) return double.nan;
    value = value * base + digit;
  }
  return value;
}

/// The value of an ASCII hexadecimal digit, `null` for any other code unit.
int? _hexDigitValue(int unit) {
  if (unit >= 0x30 && unit <= 0x39) return unit - 0x30;
  if (unit >= 0x61 && unit <= 0x66) return unit - 0x61 + 10;
  if (unit >= 0x41 && unit <= 0x46) return unit - 0x41 + 10;
  return null;
}

/// Whether unsigned [text] is a decimal literal: digits with an optional
/// fraction, or a fraction alone, then an optional exponent of signed or
/// unsigned digits.
bool _isDecimalLiteral(String text) {
  var index = 0;
  int digits() {
    final start = index;
    while (index < text.length &&
        text.codeUnitAt(index) >= 0x30 &&
        text.codeUnitAt(index) <= 0x39) {
      index += 1;
    }
    return index - start;
  }

  var mantissa = digits();
  if (index < text.length && text.codeUnitAt(index) == 0x2e) {
    index += 1;
    mantissa += digits();
  }
  if (mantissa == 0) return false;
  if (index < text.length &&
      (text.codeUnitAt(index) == 0x65 || text.codeUnitAt(index) == 0x45)) {
    index += 1;
    if (index < text.length &&
        (text.codeUnitAt(index) == 0x2b || text.codeUnitAt(index) == 0x2d)) {
      index += 1;
    }
    if (digits() == 0) return false;
  }
  return index == text.length;
}
