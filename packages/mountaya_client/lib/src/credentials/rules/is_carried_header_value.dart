/// Whether [value] is empty or white space alone, which is a missing value rather than a
/// malformed one.
///
/// White space is Unicode's `White_Space` property, spelled out so that every target reads
/// the same set.
bool isBlankHeaderValue(String value) => value.codeUnits.every(_isWhiteSpace);

/// Whether every character of [value] is one a header carries on every client the transport sends
/// through: printable ASCII, U+0020 to U+007E.
///
/// A control character is none, a line break, a tab, DEL and the C1 controls included, and neither
/// is a character past ASCII, Latin-1's own among them (SPEC.md section 11): `dart:io`'s
/// `HttpHeaders` throws as the request is written on any character past U+007F, a client that took
/// one would send it in an encoding of its own, and a request that failed as it was written would be
/// read as one that never arrived, and repeated.
///
/// Every member of a credential, the client's language, an `Idempotency-Key`, an `If-Match`, a
/// caller's own header, a visitor's `Cookie`, the position a stream resumes from and the media type
/// of a part of a form ride a request as a header, so each is held to this before any request
/// leaves the process.
bool isCarriedHeaderValue(String value) =>
    value.codeUnits.every((unit) => unit >= 0x20 && unit <= 0x7e);

bool _isWhiteSpace(int code) =>
    (code >= 0x09 && code <= 0x0d) ||
    code == 0x20 ||
    code == 0x85 ||
    code == 0xa0 ||
    code == 0x1680 ||
    (code >= 0x2000 && code <= 0x200a) ||
    code == 0x2028 ||
    code == 0x2029 ||
    code == 0x202f ||
    code == 0x205f ||
    code == 0x3000;
