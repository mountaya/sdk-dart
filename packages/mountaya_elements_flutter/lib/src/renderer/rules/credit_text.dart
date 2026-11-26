import 'package:mountaya_geo/mountaya_geo.dart';

/// The greatest Unicode code point.
const int _lastScalar = 0x10FFFF;

/// The first and the last of the surrogates, which name no character.
const int _firstSurrogate = 0xD800;
const int _lastSurrogate = 0xDFFF;

/// The address a credit's [markup] links to, the value of its first `href` with its character
/// references read, or `null` where it names none or one that is no web address, so a credit
/// never opens a script (`map.style.attribution`).
String? creditLink(String markup) {
  final match = RegExp(
    'href\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\')',
  ).firstMatch(markup);
  final written = match?[1] ?? match?[2];
  if (written == null) return null;
  final address = trimWhiteSpace(creditText(written));
  return isWebAddress(address) ? address : null;
}

/// A credit's text as a reader reads it (`map.style.attribution`): its [markup] taken off and its
/// character references written as the characters they are.
///
/// A numeric reference naming no Unicode scalar, past U+10FFFF or a surrogate, is kept as it was
/// written, as `sdk-kotlin` keeps it, and so is a named one it does not know.
String creditText(String markup) {
  final text = markup.replaceAll(RegExp('<[^>]*>'), '');
  return text.replaceAllMapped(
    RegExp('&(#[xX][0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);'),
    (match) {
      final written = match[0] ?? '';
      final name = match[1] ?? '';
      if (name.startsWith('#x') || name.startsWith('#X')) {
        return _scalarText(int.tryParse(name.substring(2), radix: 16)) ??
            written;
      }
      if (name.startsWith('#')) {
        return _scalarText(int.tryParse(name.substring(1))) ?? written;
      }
      return switch (name) {
        'copy' => '©',
        'amp' => '&',
        'lt' => '<',
        'gt' => '>',
        'quot' => '"',
        'apos' => "'",
        'nbsp' => '\u00a0',
        'reg' => '®',
        _ => written,
      };
    },
  );
}

/// The text of the Unicode scalar [code], or `null` where it names none: no number, one past
/// U+10FFFF, or a surrogate, which no character is.
String? _scalarText(int? code) {
  if (code == null || code < 0 || code > _lastScalar) return null;
  if (code >= _firstSurrogate && code <= _lastSurrogate) return null;
  return String.fromCharCode(code);
}
