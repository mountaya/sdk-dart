import 'dart:io';

import 'package:path/path.dart' as p;

import 'elements_table_exception.dart';
import 'glyphs_printer.dart';
import 'glyphs_table.dart';
import 'notices_printer.dart';
import 'printed_header.dart';
import 'strict_json.dart';
import 'tokens_printer.dart';
import 'tokens_table.dart';
import 'words_printer.dart';

/// The directories, relative to the repository's root, a third-party notices
/// file is printed into: the root, and each package whose files carry the
/// glyphs' markup, since a package's directory is published alone.
const List<String> noticeDirectories = [
  '',
  'packages/mountaya_geo',
  'packages/mountaya_elements_flutter',
];

/// The file each package's notices are printed in.
const String noticesFile = 'THIRD-PARTY-NOTICES.txt';

/// Every file the elements' tables at [elementsDirectory], the contract's
/// `sdk/elements/`, print, by its path relative to the repository's root.
///
/// The words, the tokens and the glyph table print into
/// `packages/mountaya_geo/lib/src/generated/`, one file a printed declaration,
/// and `NOTICE` into a `THIRD-PARTY-NOTICES.txt` at the root and in each
/// package that carries the glyphs. A table the printer cannot print whole
/// throws an [ElementsTableException], and nothing is printed partially.
Map<String, String> printElements(
  String elementsDirectory, {
  required String digest,
}) {
  String read(String file) {
    final path = p.join(elementsDirectory, file);
    try {
      return File(path).readAsStringSync();
    } on FileSystemException catch (error) {
      throw ElementsTableException(
        'sdk/elements/$file cannot be read: ${error.message}',
      );
    }
  }

  return printElementTables(
    words: read('words.json'),
    tokens: read('tokens.json'),
    glyphs: read('glyphs.json'),
    notice: read('NOTICE'),
    digest: digest,
  );
}

/// Every file the four tables print, as [printElements] answers, from their
/// texts: [words], [tokens] and [glyphs] the JSON of `words.json`,
/// `tokens.json` and `glyphs.json`, and [notice] the text of `NOTICE`, each
/// Dart file's header naming [digest], the model digest it was printed under;
/// refused where [digest] is no model digest.
Map<String, String> printElementTables({
  required String words,
  required String tokens,
  required String glyphs,
  required String notice,
  required String digest,
}) {
  if (!isModelDigest(digest)) {
    throw ElementsTableException(
      '`$digest` is no model digest, 64 lowercase hexadecimal digits',
    );
  }
  final wordsJson = decodeStrictJson(words, 'sdk/elements/words.json');
  final tokensTable = TokensTable.read(
    decodeStrictJson(tokens, 'sdk/elements/tokens.json'),
  );
  final glyphsTable = GlyphsTable.read(
    decodeStrictJson(glyphs, 'sdk/elements/glyphs.json'),
    tokensTable,
  );
  final licence = licenceOf(notice);
  final printed = <String, String>{
    '$generatedDirectory/elements_word_bundle.dart': printWordBundle(
      wordsJson,
      digest: digest,
    ),
    '$generatedDirectory/language_endonyms.dart': printLanguageEndonyms(
      wordsJson,
      digest: digest,
    ),
    '$generatedDirectory/element_tokens.dart': printElementTokens(
      tokensTable,
      digest: digest,
    ),
    if (tokensTable.layout.isNotEmpty)
      '$generatedDirectory/element_layout.dart': printElementLayout(
        tokensTable,
        digest: digest,
      ),
    '$generatedDirectory/artwork_drawings.dart': printArtwork(
      glyphsTable,
      digest: digest,
    ),
    for (final set in glyphsTable.sets)
      '$generatedDirectory/${glyphSetFile(set)}': printGlyphSet(
        set,
        package: glyphsTable.package,
        version: glyphsTable.version,
        licence: licence,
        digest: digest,
      ),
    for (final directory in noticeDirectories)
      p.posix.join(directory, noticesFile): printNotices(
        glyphsTable,
        licence,
        directory: directory,
      ),
  };
  final paths = printed.keys.toList()..sort();
  return {for (final path in paths) path: printed[path] ?? ''};
}
