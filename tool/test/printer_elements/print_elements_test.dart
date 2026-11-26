import 'dart:io';

import 'package:mountaya_tool/src/printer/elements/elements_table_exception.dart';
import 'package:mountaya_tool/src/printer/elements/print_elements.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The printer of the elements' data against miniature tables holding one of
/// every kind, compared byte for byte with the files it is meant to print.
///
/// The miniatures sit in `tables/` and the files they print in `golden/`, at
/// the path the printer answers with `.golden` after it, so no golden Dart file
/// is analysed as source. `MOUNTAYA_GOLDEN=write` rewrites the golden files
/// after a deliberate change to the printer, and the diff is what a reviewer
/// reads.
void main() {
  // The digest every printed header names, a model digest of the miniatures'
  // own.
  const digest =
      '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
  final here = p.join('test', 'printer_elements');
  String miniature(String file) =>
      File(p.join(here, 'tables', file)).readAsStringSync();

  Map<String, String> printed({
    String? words,
    String? tokens,
    String? glyphs,
    String? notice,
  }) => printElementTables(
    words: words ?? miniature('words.json'),
    tokens: tokens ?? miniature('tokens.json'),
    glyphs: glyphs ?? miniature('glyphs.json'),
    notice: notice ?? miniature('NOTICE'),
    digest: digest,
  );

  /// What printing the miniatures with one table replaced refuses, or `null`.
  String? refusal({
    String? words,
    String? tokens,
    String? glyphs,
    String? notice,
  }) {
    try {
      printed(words: words, tokens: tokens, glyphs: glyphs, notice: notice);
      return null;
    } on ElementsTableException catch (refused) {
      return refused.message;
    }
  }

  test('the miniature tables print the golden files byte for byte', () {
    final files = printed();
    final golden = Directory(p.join(here, 'golden'));
    if (Platform.environment['MOUNTAYA_GOLDEN'] == 'write') {
      if (golden.existsSync()) golden.deleteSync(recursive: true);
      for (final MapEntry(key: path, value: text) in files.entries) {
        File(p.join(golden.path, '$path.golden'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(text);
      }
    }
    final expected = {
      for (final file in golden.listSync(recursive: true).whereType<File>())
        p.posix
            .joinAll(p.split(p.relative(file.path, from: golden.path)))
            .replaceFirst(RegExp(r'\.golden$'), ''): file
            .readAsStringSync(),
    };
    expect(
      files.keys.toList()..sort(),
      expected.keys.toList()..sort(),
      reason: 'the golden files are not the files the miniatures print',
    );
    for (final MapEntry(key: path, value: text) in files.entries) {
      expect(text, expected[path], reason: path);
    }
  });

  test('printing is deterministic', () {
    expect(printed(), printed());
  });

  test('every Dart file says it is printed, and each glyph set file carries '
      "the licences but not the notice's own paragraph", () {
    final files = printed();
    final dart = {
      for (final MapEntry(:key, :value) in files.entries)
        if (key.endsWith('.dart')) key: value,
    };
    final sets = [
      for (final path in dart.keys)
        if (path.endsWith('_glyph_set.dart')) p.posix.basename(path),
    ]..sort();

    expect(sets, ['control_glyph_set.dart', 'marker_glyph_set.dart']);
    for (final MapEntry(key: path, value: text) in dart.entries) {
      expect(
        text,
        startsWith('// GENERATED FILE. DO NOT EDIT.\n'),
        reason: path,
      );
      final carries = path.endsWith('_glyph_set.dart');
      expect(text.contains('// ISC License\n'), carries, reason: path);
      expect(
        text.contains(
          '// The MIT License (MIT) (for the icons listed above)\n',
        ),
        carries,
        reason: path,
      );
      expect(text, isNot(contains('beside this file')), reason: path);
    }
    for (final directory in noticeDirectories) {
      final notices = files[p.posix.join(directory, noticesFile)];
      expect(notices, isNotNull, reason: directory);
      expect(notices, startsWith('Third-party licences in '));
      expect(notices, contains('ISC License\n'));
      expect(notices, isNot(contains('beside this file')));
    }
  });

  test('a member a table gains that the printer has no place for is refused, '
      'never skipped', () {
    final sizes = miniature('tokens.json')
        .replaceFirst('"dashes": {', '"sizes": {}, "dashes": {');
    final studio = miniature('glyphs.json')
        .replaceFirst('"artwork": [', '"studio": {}, "artwork": [');
    final colour = miniature(
      'tokens.json',
    ).replaceFirst('{ "hex": "#1c7ed6" }', '{ "hex": "#1c7ed6", "name": "b" }');
    final twice = miniature('tokens.json').replaceFirst(
      '"accent": { "light":',
      '"accent": { "light": { "hex": "#000000" }, "light":',
    );

    expect(
      refusal(tokens: sizes),
      contains('`sizes`, which this printer has no place for'),
    );
    expect(refusal(glyphs: studio), contains('`studio`'));
    expect(refusal(tokens: colour), contains('`name`'));
    expect(refusal(tokens: twice), contains('writes `light` twice'));
    expect(
      refusal(words: '{ "languages": '),
      contains('words.json is not JSON'),
    );
  });

  test('a measure, a drawing opacity, a shadow or a gradient the table cannot '
      'hold faithfully is refused', () {
    final tokens = miniature('tokens.json');
    final glyphs = miniature('glyphs.json');
    final columns = tokens.replaceFirst(
      '"panel-layer-card-columns": 3',
      '"panel-layer-card-columns": 2.5',
    );
    final width = tokens.replaceFirst(
      '"panel-width": 340',
      '"panel-width": "wide"',
    );
    final opacity = glyphs.replaceFirst('"opacity": 0.9', '"opacity": 1.2');
    final blur = glyphs.replaceFirst('"blur": 12.1452', '"blur": -1');
    final stops = glyphs.replaceFirst(
      '[{ "offset": 0, "hex": "#090b0e" }, ',
      '[',
    );
    final order = glyphs.replaceFirst(
      '{ "offset": 0, "hex": "#090b0e" }',
      '{ "offset": 1, "hex": "#090b0e" }, { "offset": 0.5, "hex": "#090b0e" }',
    );
    final both = glyphs.replaceFirst(
      '"fill": { "linear":',
      '"fill": { "hex": "#ffffff", "linear":',
    );
    final printedDigest =
        printed()['packages/mountaya_geo/lib/src/generated/element_tokens.dart'];

    expect(refusal(tokens: columns), contains('no whole number above 0'));
    expect(refusal(tokens: width), contains('no finite number'));
    expect(refusal(glyphs: opacity), contains('from 0 to 1'));
    expect(refusal(glyphs: blur), contains('`blur`'));
    expect(refusal(glyphs: stops), contains('two stops or more'));
    expect(refusal(glyphs: order), contains('`offset`'));
    expect(refusal(glyphs: both), contains('beside a colour'));
    expect(printedDigest, contains('// $digest.\n'));
    expect(
      () => printElementTables(
        words: miniature('words.json'),
        tokens: tokens,
        glyphs: glyphs,
        notice: miniature('NOTICE'),
        digest: 'not a digest',
      ),
      throwsA(isA<ElementsTableException>()),
    );
  });

  test('a word that is no string, counted word or section is refused', () {
    final number = miniature('words.json')
        .replaceFirst('"close": "Close"', '"close": 3');
    final mixed = miniature(
      'words.json',
    ).replaceFirst('"title": "Zoom in"', '"title": "Zoom in", "one": "A zoom"');
    final noEnglish = miniature('words.json')
        .replaceFirst('"en": {\n      "controls"', '"de": {\n      "controls"');
    final language = miniature('words.json')
        .replaceFirst('"ja": "日本語"', '"JA": "日本語"');

    expect(refusal(words: number), contains('`en.controls.close` is a number'));
    expect(refusal(words: mixed), contains('is no counted word'));
    expect(refusal(words: noEnglish), contains('carries no English'));
    expect(refusal(words: language), contains('`JA`'));
  });

  test('a colour, a token or a drawing the table cannot hold faithfully is '
      'refused', () {
    final tokens = miniature('tokens.json');
    final glyphs = miniature('glyphs.json');
    final short = tokens.replaceFirst('#1c7ed6', '#FFF');
    final opacity = tokens.replaceFirst('"opacity": 0.12', '"opacity": 1.5');
    final twice = tokens.replaceFirst('"profile-cursor-dash"', '"control-bg"');
    final reserved = tokens.replaceFirst('"accent"', '"class"');
    final noLight = tokens.replaceFirst(
      '"accent": { "light":',
      '"accent": { "dark":',
    );
    final token = glyphs.replaceFirst(
      '{ "token": "control-bg" }',
      '{ "token": "control-background" }',
    );
    final width = glyphs.replaceFirst(', "width": 1 }', ' }');
    final glyph = glyphs.replaceFirst('"name": "map-pin"', '"name": "airport"');
    // A stroke set of no width draws nothing, where a fill set of none is
    // drawn.
    final noWidth = glyphs.replaceFirst(
      '"strokeWidth": 2,\n    "viewBox": 24,\n    "glyphs": [{',
      '"strokeWidth": 0,\n    "viewBox": 24,\n    "glyphs": [{',
    );
    final fillNoWidth = noWidth.replaceFirst(
      '"paint": "stroke",\n    "strokeWidth": 0',
      '"paint": "fill",\n    "strokeWidth": 0',
    );

    expect(refusal(tokens: short), contains('six lowercase digits'));
    expect(refusal(tokens: opacity), contains('from 0 to 1'));
    expect(refusal(tokens: twice), contains('prints as `controlBg`'));
    expect(refusal(tokens: reserved), contains('no Dart member'));
    expect(refusal(tokens: noLight), contains('states no light value'));
    expect(
      refusal(glyphs: token),
      contains('names no colour of the tokens table'),
    );
    expect(refusal(glyphs: width), contains('states no `width`'));
    expect(refusal(glyphs: glyph), contains('`airport` twice'));
    expect(noWidth, isNot(glyphs));
    expect(
      refusal(glyphs: noWidth),
      contains('states no `strokeWidth` above 0'),
    );
    expect(refusal(glyphs: fillNoWidth), isNull);
  });

  test('a notice carrying no ISC and MIT licence is refused', () {
    expect(
      refusal(notice: 'Lucide is licensed.\n'),
      contains('carries no ISC and MIT licence'),
    );
  });
}
