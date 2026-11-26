/// The value [headers] hold under [name], its letters compared without regard to case, ASCII's
/// alone folded as an HTTP field name's are, or `null` where they hold none
/// (`Response.header`, `BinaryResponse.header`).
///
/// The transport keeps an answer's names in lower case, so a name is read there first, and a map
/// written with names of another case, as a test's stand-in for an answer may be, is read by
/// comparing each name folded.
String? headerValue(Map<String, String> headers, String name) {
  final folded = _asciiLowerCase(name);
  if (headers[folded] case final value?) return value;
  for (final MapEntry(:key, :value) in headers.entries) {
    if (_asciiLowerCase(key) == folded) return value;
  }
  return null;
}

String _asciiLowerCase(String text) => String.fromCharCodes([
  for (final unit in text.codeUnits)
    unit >= 0x41 && unit <= 0x5a ? unit + 0x20 : unit,
]);
