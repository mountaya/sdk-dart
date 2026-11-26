import '../../style/rules/ascii_lowercase.dart';
import '../../style/rules/trim_white_space.dart';

/// The values an attribute read as a keyword may state, compared with the ASCII
/// capitals folded, by the attribute: a fill and a stroke name no colour of
/// their own, the current colour or none, and a line's cap and join are the
/// keywords SVG spells them with.
const Map<String, Set<String>> _glyphKeywords = {
  'fill': {'currentcolor', 'none'},
  'stroke': {'currentcolor', 'none'},
  'stroke-linecap': {'butt', 'round', 'square'},
  'stroke-linejoin': {'arcs', 'bevel', 'miter', 'miter-clip', 'round'},
};

/// The attribute whose value is kept only as a plain number of at least 1.
const String _miterLimit = 'stroke-miterlimit';

/// The value an attribute of the glyph attributes named [name] is kept with,
/// or `null` for one a glyph may not carry.
///
/// A fill, a stroke, a cap and a join are kept, past the white space at their
/// ends, where the value is one of the keywords the attribute takes in any
/// letter case, as written. A miter limit is kept, past the same white space,
/// where it is a plain number of at least 1: ASCII digits with at most one
/// decimal point, a digit on one side of it at least, and no sign, unit or
/// exponent, so `4.` and `.5` are numbers and `+10`, `1e1` and `10px` are not,
/// and `.5` is below 1. Every other attribute is kept as written. `glyphPaint`
/// reads a shape's own paint through it, so a value the parse would drop is no
/// statement, whoever built the shape.
String? keptGlyphValue(String name, String value) {
  if (_glyphKeywords[name] case final keywords?) {
    final trimmed = trimWhiteSpace(value);
    return keywords.contains(asciiLowercase(trimmed)) ? trimmed : null;
  }
  if (name != _miterLimit) return value;
  final limit = trimWhiteSpace(value);
  return _isPlainNumber(limit) && plainNumberValue(limit) >= 1 ? limit : null;
}

/// The value of [plain], a plain number as [keptGlyphValue] keeps one, a point
/// with no digit on one side read with a 0 there, so every target reads it
/// alike.
double plainNumberValue(String plain) => double.parse(
  '${plain.startsWith('.') ? '0' : ''}$plain${plain.endsWith('.') ? '0' : ''}',
);

/// Whether [text] is a plain number: ASCII digits with at most one decimal
/// point, and a digit on one side of it at least.
bool _isPlainNumber(String text) {
  var digits = 0;
  var points = 0;
  for (final unit in text.codeUnits) {
    if (unit >= 0x30 && unit <= 0x39) {
      digits += 1;
    } else if (unit == 0x2e && points == 0) {
      points += 1;
    } else {
      return false;
    }
  }
  return digits > 0;
}
