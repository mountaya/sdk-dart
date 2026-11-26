import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// The inputs of `modelDigest`, each a path from the contract checkout's root, in the order the
/// digest reads them (`sdk/SPEC.md` section 11): the model and the elements' tables, the files
/// the printer reads.
///
/// The sources the glyph table is built from are none, since the printer reads the table they
/// build.
const List<String> modelDigestInputs = [
  'sdk/model.json',
  'sdk/elements/words.json',
  'sdk/elements/tokens.json',
  'sdk/elements/glyphs.json',
  'sdk/elements/NOTICE',
];

/// The digest of what this repository prints from, read from the contract checkout at [root]:
/// SHA-256 over each of [modelDigestInputs] in order, each written as its path, a line feed, its
/// length in bytes in decimal digits, a line feed and its bytes exactly as the checkout holds
/// them, in 64 lowercase hexadecimal characters (`sdk/SPEC.md` section 11).
///
/// It names the exact model and tables a surface was printed from and a conformance report ran
/// against, which the contract's tag cannot between two tags.
String modelDigest(String root) => modelDigestOf({
  for (final path in modelDigestInputs)
    path: File(p.joinAll([root, ...path.split('/')])).readAsBytesSync(),
});

/// The digest of [inputs], each file's bytes by its path from the checkout's root, read in the
/// order [modelDigestInputs] gives; an input it does not hold is refused with a [StateError].
String modelDigestOf(Map<String, List<int>> inputs) {
  final bytes = <int>[];
  for (final path in modelDigestInputs) {
    final file = inputs[path];
    if (file == null) {
      throw StateError('the digest reads $path, which it was not handed');
    }
    bytes
      ..addAll(utf8.encode('$path\n${file.length}\n'))
      ..addAll(file);
  }
  return sha256.convert(bytes).toString();
}
