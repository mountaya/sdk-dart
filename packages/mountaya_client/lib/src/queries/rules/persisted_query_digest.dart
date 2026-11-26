import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Returns the digest a persisted-query request sends for [document]: SHA-256 over the document's
/// exact UTF-8 bytes, in lowercase hexadecimal (`transport.data.apq-digest`).
///
/// The server recomputes the digest from the bytes it stores and compares the two strings, so any
/// other digest is not slower but wrong. Whitespace is part of the document.
String persistedQueryDigest(String document) =>
    sha256.convert(utf8.encode(document)).toString();
