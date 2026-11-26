import '../contracts/signature_header.dart';

/// The largest `t` read, the largest whole number a double holds exactly, so every SDK reads alike.
const int largestSignedSeconds = 9007199254740991;

/// Whether [header] is one the request does not carry, or one that holds nothing but white space,
/// which states no signature.
bool isMissingSignatureHeader(String? header) =>
    header == null || header.codeUnits.every(_isWhiteSpace);

/// Reads [header], or returns `null` where it is not one: an element that is no `key=value` pair,
/// no `t` or more than one, a `t` that is not whole seconds in digits alone, or no `v1`.
///
/// The elements are what lies between the commas, each key and value with the white space around
/// it trimmed, and the first `=` of an element divides its key from its value. A key other than `t`
/// and `v1` names a signature scheme this release does not compute and is passed over, so a header
/// that adds one beside `v1` still verifies.
SignatureHeader? readSignatureHeader(String header) {
  final timestamps = <String>[];
  final signatures = <String>[];
  for (final element in header.split(',')) {
    final separator = element.indexOf('=');
    if (separator < 0) return null;
    final key = _trimmed(element.substring(0, separator));
    final value = _trimmed(element.substring(separator + 1));
    switch (key) {
      case 't':
        timestamps.add(value);
      case 'v1':
        signatures.add(value);
    }
  }
  if (timestamps.length != 1) return null;
  final stated = timestamps.single;
  final timestamp = _wholeSeconds(stated);
  if (timestamp == null || signatures.isEmpty) return null;
  return SignatureHeader(
    stated: stated,
    timestamp: timestamp,
    signatures: signatures,
  );
}

/// Reads a `t` written in the digits `0` to `9` alone, leading zeros included, or `null` where it
/// is empty, holds any other character, or names more than [largestSignedSeconds].
int? _wholeSeconds(String text) {
  if (text.isEmpty) return null;
  var value = 0;
  for (final unit in text.codeUnits) {
    if (unit < 0x30 || unit > 0x39) return null;
    value = value * 10 + (unit - 0x30);
    if (value > largestSignedSeconds) return null;
  }
  return value;
}

String _trimmed(String text) {
  var start = 0;
  var end = text.length;
  while (start < end && _isWhiteSpace(text.codeUnitAt(start))) {
    start += 1;
  }
  while (end > start && _isWhiteSpace(text.codeUnitAt(end - 1))) {
    end -= 1;
  }
  return text.substring(start, end);
}

/// The white space trimmed from either end of a key and a value: HTTP's own, and every other
/// character ECMAScript's `trim` removes, so a header reads here as the other SDKs read it.
bool _isWhiteSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0d) ||
    unit == 0x20 ||
    unit == 0xa0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200a) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202f ||
    unit == 0x205f ||
    unit == 0x3000 ||
    unit == 0xfeff;
