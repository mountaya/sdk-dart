import 'dart:convert';

const String _hex = '0123456789ABCDEF';

/// Returns [value] as one path segment, or one query name or value: every byte of its UTF-8 that
/// RFC 3986 does not leave unreserved is percent-encoded, in uppercase hexadecimal.
///
/// A path parameter is a value, never a path, so a `/` in it is escaped rather than read as a
/// separator, and a `+`, a `&` or a `=` inside a query value stays inside it.
String encodePathSegment(String value) {
  final buffer = StringBuffer();
  for (final byte in utf8.encode(value)) {
    if (_isUnreserved(byte)) {
      buffer.writeCharCode(byte);
    } else {
      buffer
        ..write('%')
        ..write(_hex[byte >> 4])
        ..write(_hex[byte & 0x0f]);
    }
  }
  return buffer.toString();
}

bool _isUnreserved(int byte) =>
    (byte >= 0x41 && byte <= 0x5a) ||
    (byte >= 0x61 && byte <= 0x7a) ||
    (byte >= 0x30 && byte <= 0x39) ||
    byte == 0x2d ||
    byte == 0x2e ||
    byte == 0x5f ||
    byte == 0x7e;
