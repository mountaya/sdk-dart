import 'dart:convert';

import '../../style/rules/trim_white_space.dart';

/// The schemes an address may open with, each in lower case and followed by
/// two slashes.
const List<String> _schemes = ['http://', 'https://'];

/// The highest port a host may name.
const int _maxPort = 65535;

/// The highest value one part of a dotted IPv4 address holds.
const int _maxIpv4Part = 255;

/// The parts of an IPv4 address.
const int _ipv4Parts = 4;

/// The 16-bit pieces of an IPv6 address; its trailing IPv4 form stands for
/// two.
const int _ipv6Pieces = 8;

/// The most hexadecimal digits one IPv6 piece holds.
const int _ipv6PieceDigits = 4;

/// The characters a host may not hold once its escapes are read.
const String _forbiddenHostCharacters = ' #%/:<>?@[\\]^|';

/// A number of an IPv4 address too large to read, which is past every limit
/// an address holds and still a number.
const int _pastEveryLimit = 0x7fffffffffffffff;

/// The digit zero of every run of decimal digits in the basic plane, general
/// category Nd in Unicode 16.0.0: each run holds the ten digits from zero to
/// nine in order, which Unicode keeps true of every run it assigns.
///
/// These are the digits Kotlin's `digitToIntOrNull` reads in a number ending a
/// host, and `sdk-swift` with it.
const List<int> _decimalDigitZeros = [
  0x0030, 0x0660, 0x06f0, 0x07c0, 0x0966, 0x09e6, 0x0a66, 0x0ae6, 0x0b66, //
  0x0be6, 0x0c66, 0x0ce6, 0x0d66, 0x0de6, 0x0e50, 0x0ed0, 0x0f20, 0x1040, //
  0x1090, 0x17e0, 0x1810, 0x1946, 0x19d0, 0x1a80, 0x1a90, 0x1b50, 0x1bb0, //
  0x1c40, 0x1c50, 0xa620, 0xa8d0, 0xa900, 0xa9d0, 0xa9f0, 0xaa50, 0xabf0, //
  0xff10, //
];

/// The first code unit of the fullwidth capital and small Latin letters,
/// which a number in a host reads as the ASCII letters they stand for.
const int _fullwidthCapitalA = 0xff21;
const int _fullwidthSmallA = 0xff41;

/// Whether [address], read as written, is a web address the API accepts on a
/// write (`geo.profile.web-address`), so a form shows its field error by it:
/// an absolute `http` or `https` address, the scheme in lower case, two
/// slashes, then a host, and nothing the API's parser refuses.
///
/// Refused are: a control character anywhere, U+0000 to U+001F and U+007F;
/// white space or a backslash before the host ends; no host; a percent sign
/// that two hexadecimal digits do not follow, outside the query, where the API
/// reads the query as written; and an escape in the host that spells an ASCII
/// character. The host is then read as a URL parser reads it: an IPv6 literal
/// in brackets holds a well-formed address, a name holds no character a host
/// may not, its escapes spell UTF-8, and a name ending in a number is a
/// well-formed IPv4 address; a port is a number up to 65,535.
///
/// A number ending a name is read in any script's decimal digits, as both
/// native SDKs read it, so a name ending in Arabic-Indic or fullwidth digits
/// is refused, as a URL parser refuses it after its mapping and its
/// bidirectional rule. A port, a dotted IPv4 address and an escape are read in
/// ASCII digits alone.
///
/// White space at either end is no part of an address, so
/// `  https://refuge.example ` is refused here; `linkedWebAddress` reads a
/// stored address past it.
bool isWebAddress(String address) {
  final scheme = _schemes.where(address.startsWith).firstOrNull;
  if (scheme == null) return false;
  for (final unit in address.codeUnits) {
    if (unit < 0x20 || unit == 0x7f) return false;
  }
  final afterScheme = address.substring(scheme.length);
  // The host the API reads runs up to the first `/`, `?` or `#`, and holds
  // no white space or backslash.
  var hostEnd = afterScheme.length;
  for (var index = 0; index < afterScheme.length; index++) {
    final unit = afterScheme.codeUnitAt(index);
    if (unit == 0x2f || unit == 0x3f || unit == 0x23) {
      hostEnd = index;
      break;
    }
  }
  final authority = afterScheme.substring(0, hostEnd);
  if (authority.isEmpty ||
      authority.codeUnits.any((unit) => isWhiteSpace(unit) || unit == 0x5c)) {
    return false;
  }
  if (_holdsMalformedEscape(address)) return false;
  final hostAndPort = authority.substring(authority.lastIndexOf('@') + 1);
  if (_holdsAsciiEscape(hostAndPort)) return false;
  return _isHostAndPort(hostAndPort);
}

/// Whether a percent sign outside the query opens no escape, two hexadecimal
/// digits following it.
bool _holdsMalformedEscape(String address) {
  final hash = address.indexOf('#');
  final beforeFragment = hash < 0 ? address : address.substring(0, hash);
  final fragment = hash < 0 ? '' : address.substring(hash + 1);
  final query = beforeFragment.indexOf('?');
  final beforeQuery = query < 0
      ? beforeFragment
      : beforeFragment.substring(0, query);
  return _isMalformedEscape(beforeQuery) || _isMalformedEscape(fragment);
}

/// Whether [text] holds a percent sign that two hexadecimal digits do not
/// follow.
bool _isMalformedEscape(String text) {
  for (var index = 0; index < text.length; index++) {
    if (text.codeUnitAt(index) != 0x25) continue;
    if (index + 2 >= text.length ||
        !_isHexDigit(text.codeUnitAt(index + 1)) ||
        !_isHexDigit(text.codeUnitAt(index + 2))) {
      return true;
    }
  }
  return false;
}

/// Whether [host] holds an escape that spells an ASCII character, `%00` to
/// `%7F`.
bool _holdsAsciiEscape(String host) {
  for (var index = 0; index + 2 < host.length; index++) {
    if (host.codeUnitAt(index) != 0x25) continue;
    final high = host.codeUnitAt(index + 1);
    if (high >= 0x30 &&
        high <= 0x37 &&
        _isHexDigit(host.codeUnitAt(index + 2))) {
      return true;
    }
  }
  return false;
}

/// Whether [hostAndPort] is a host a URL parser reads, then an optional port.
bool _isHostAndPort(String hostAndPort) {
  final String host;
  final String? port;
  if (hostAndPort.startsWith('[')) {
    final close = hostAndPort.indexOf(']');
    if (close < 0 || !_isIpv6(hostAndPort.substring(1, close))) return false;
    final rest = hostAndPort.substring(close + 1);
    if (rest.isNotEmpty && !rest.startsWith(':')) return false;
    host = hostAndPort.substring(0, close + 1);
    port = rest.isEmpty ? null : rest.substring(1);
  } else {
    final colon = hostAndPort.indexOf(':');
    host = colon < 0 ? hostAndPort : hostAndPort.substring(0, colon);
    port = colon < 0 ? null : hostAndPort.substring(colon + 1);
    if (!_isDomain(host)) return false;
  }
  return host.isNotEmpty && (port == null || _isPort(port));
}

/// Whether [port] is empty, the scheme's own, or a decimal number up to
/// [_maxPort].
bool _isPort(String port) {
  if (!port.codeUnits.every(_isDecimalDigit)) return false;
  var start = 0;
  while (start < port.length && port.codeUnitAt(start) == 0x30) {
    start += 1;
  }
  final significant = port.substring(start);
  return significant.isEmpty ||
      (significant.length <= '$_maxPort'.length &&
          int.parse(significant) <= _maxPort);
}

/// Whether [host] is a name a URL parser reads: not empty once its escapes
/// are read, its escapes spelling UTF-8, no character a host may not hold,
/// and, where it ends in a number, an IPv4 address.
bool _isDomain(String host) {
  final decoded = _percentDecoded(host);
  if (decoded == null || decoded.isEmpty) return false;
  for (final unit in decoded.codeUnits) {
    if (_forbiddenHostCharacters.codeUnits.contains(unit)) return false;
  }
  return !_endsInNumber(decoded) || _isIpv4(decoded);
}

/// [text] with its escapes read as UTF-8, or `null` where they spell none.
String? _percentDecoded(String text) {
  if (!text.contains('%')) return text;
  // Read over the UTF-8 bytes: a percent sign and its digits are ASCII, so an
  // escape is three bytes.
  final source = utf8.encode(text);
  final bytes = <int>[];
  var index = 0;
  while (index < source.length) {
    if (source[index] == 0x25 && index + 2 < source.length) {
      final value = int.tryParse(
        String.fromCharCodes(source.sublist(index + 1, index + 3)),
        radix: 16,
      );
      if (value == null) return null;
      bytes.add(value);
      index += 3;
    } else {
      bytes.add(source[index]);
      index += 1;
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return null;
  }
}

/// The labels of [host], past one trailing dot.
List<String> _labels(String host) {
  final labels = host.split('.');
  if (labels.length > 1 && labels.last.isEmpty) labels.removeLast();
  return labels;
}

/// Whether [host] ends in a number, as a URL parser reads it: its last label,
/// past one trailing dot, is all decimal digits or a number [_ipv4Number]
/// reads, its digits those of any script.
bool _endsInNumber(String host) {
  final last = _labels(host).last;
  return last.isNotEmpty &&
      (last.codeUnits.every(_isDecimalDigit) || _ipv4Number(last) != null);
}

/// Whether [host] is an IPv4 address as a URL parser reads one: up to four
/// numbers, the last filling the rest.
bool _isIpv4(String host) {
  final parts = _labels(host);
  if (parts.length > _ipv4Parts) return false;
  final numbers = <int>[];
  for (final part in parts) {
    final number = _ipv4Number(part);
    if (number == null) return false;
    numbers.add(number);
  }
  for (var index = 0; index < numbers.length - 1; index++) {
    if (numbers[index] > _maxIpv4Part) return false;
  }
  var limit = 1;
  for (var count = 0; count < _ipv4Parts + 1 - numbers.length; count++) {
    limit *= _maxIpv4Part + 1;
  }
  return numbers.last < limit;
}

/// One part of an IPv4 address: decimal, `0x` hexadecimal, or octal after a
/// leading zero; `null` where it is none.
///
/// A number too long for 64 bits is past every limit an address holds, and
/// still a number.
///
/// Its digits are read as `sdk-kotlin` and `sdk-swift` read them, any
/// script's decimal digit and a fullwidth Latin letter included
/// ([_numberDigitValue]): a URL parser maps a fullwidth digit to an ASCII one
/// before it reads a host, and refuses a label of Arabic-Indic digits under
/// the bidirectional rule, so a name ending in either is refused here as
/// there. The prefix is ASCII alone.
int? _ipv4Number(String part) {
  if (part.isEmpty) return null;
  final String digits;
  final int radix;
  if (part.startsWith('0x') || part.startsWith('0X')) {
    digits = part.substring(2);
    radix = 16;
  } else if (part.length > 1 && part.startsWith('0')) {
    digits = part.substring(1);
    radix = 8;
  } else {
    digits = part;
    radix = 10;
  }
  var value = 0;
  for (final unit in digits.codeUnits) {
    final digit = _numberDigitValue(unit);
    if (digit == null || digit >= radix) return null;
    value = value > (_pastEveryLimit - digit) ~/ radix
        ? _pastEveryLimit
        : value * radix + digit;
  }
  return value;
}

/// The value of the code [unit] as a digit of a number in a host, of a radix
/// up to 36, as Kotlin's `digitToIntOrNull` reads one of the basic plane: a
/// decimal digit of any script, an ASCII letter or a fullwidth Latin letter,
/// the letters from 10; `null` for any other code unit.
int? _numberDigitValue(int unit) {
  if (unit >= 0x41 && unit <= 0x5a) return unit - 0x41 + 10;
  if (unit >= 0x61 && unit <= 0x7a) return unit - 0x61 + 10;
  if (unit >= _fullwidthCapitalA && unit < _fullwidthCapitalA + 26) {
    return unit - _fullwidthCapitalA + 10;
  }
  if (unit >= _fullwidthSmallA && unit < _fullwidthSmallA + 26) {
    return unit - _fullwidthSmallA + 10;
  }
  for (final zero in _decimalDigitZeros) {
    if (unit >= zero && unit < zero + 10) return unit - zero;
  }
  return null;
}

/// Whether [text] is an IPv6 address: eight hexadecimal pieces, one run of
/// them compressed, the last two as IPv4.
bool _isIpv6(String text) {
  final compressed = text.indexOf('::');
  if (compressed >= 0 && text.indexOf('::', compressed + 1) >= 0) return false;
  final head = compressed >= 0 ? text.substring(0, compressed) : text;
  final tail = compressed >= 0 ? text.substring(compressed + 2) : '';
  final pieces = [
    if (head.isNotEmpty) ...head.split(':'),
    if (tail.isNotEmpty) ...tail.split(':'),
  ];
  var count = 0;
  for (var index = 0; index < pieces.length; index++) {
    final piece = pieces[index];
    if (index == pieces.length - 1 && piece.contains('.')) {
      if (!_isDottedIpv4(piece)) return false;
      count += 2;
    } else {
      if (piece.isEmpty ||
          piece.length > _ipv6PieceDigits ||
          !piece.codeUnits.every(_isHexDigit)) {
        return false;
      }
      count += 1;
    }
  }
  return compressed >= 0 ? count < _ipv6Pieces : count == _ipv6Pieces;
}

/// Whether [text] is four decimal numbers up to 255, dotted, none with a
/// leading zero.
bool _isDottedIpv4(String text) {
  final parts = text.split('.');
  return parts.length == _ipv4Parts &&
      parts.every(
        (part) =>
            part.isNotEmpty &&
            part.length <= 3 &&
            part.codeUnits.every(_isDecimalDigit) &&
            (part.length == 1 || part.codeUnitAt(0) != 0x30) &&
            int.parse(part) <= _maxIpv4Part,
      );
}

/// Whether the code [unit] is an ASCII decimal digit.
bool _isDecimalDigit(int unit) => unit >= 0x30 && unit <= 0x39;

/// Whether the code [unit] is a hexadecimal digit, in either case.
bool _isHexDigit(int unit) => _digitValue(unit) != null;

/// The value of an ASCII hexadecimal digit, `null` for any other code unit.
int? _digitValue(int unit) {
  if (_isDecimalDigit(unit)) return unit - 0x30;
  if (unit >= 0x61 && unit <= 0x66) return unit - 0x61 + 10;
  if (unit >= 0x41 && unit <= 0x46) return unit - 0x41 + 10;
  return null;
}
