/// The code units no line holds: a line feed, a carriage return, a next line, a line separator and
/// a paragraph separator, every character a regular expression's `.` does not match, so the rule
/// refuses what `sdk-kotlin`'s pattern refuses.
const Set<int> _lineBreaks = {0x0a, 0x0d, 0x85, 0x2028, 0x2029};

/// Whether [text] is the least RFC 3986 calls a URI, which a `format: uri` value is: a scheme, an
/// ASCII letter followed by letters, digits, `+`, `-` or `.`, then a colon, then at least one more
/// character, none of them a line break.
///
/// A path such as `/v1/x` and a host such as `www.example.com` have no scheme, so neither is one:
/// an answer carrying one fails its decode, and a request carrying one is refused before it is
/// sent, as both native SDKs refuse it.
bool hasUrlScheme(String text) {
  final colon = text.indexOf(':');
  if (colon < 1 || !_isLetter(text.codeUnitAt(0))) return false;
  for (var index = 1; index < colon; index++) {
    if (!_isSchemeUnit(text.codeUnitAt(index))) return false;
  }
  if (colon + 1 == text.length) return false;
  for (var index = colon + 1; index < text.length; index++) {
    if (_lineBreaks.contains(text.codeUnitAt(index))) return false;
  }
  return true;
}

bool _isLetter(int unit) =>
    (unit >= 0x41 && unit <= 0x5a) || (unit >= 0x61 && unit <= 0x7a);

bool _isSchemeUnit(int unit) =>
    _isLetter(unit) ||
    (unit >= 0x30 && unit <= 0x39) ||
    unit == 0x2b ||
    unit == 0x2d ||
    unit == 0x2e;
