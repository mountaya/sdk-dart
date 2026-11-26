import 'dart_layout.dart';
import 'glyphs_table.dart';
import 'printed_header.dart';

/// The file a glyph set is printed in, `marker_glyph_set.dart`.
String glyphSetFile(TableGlyphSet set) => '${set.key}_glyph_set.dart';

/// The file [set] is printed in, which prints it as `markerGlyphSet` or
/// `controlGlyphSet`, carrying the [licence] its markup is distributed under
/// in its comments, read from [package] at [version].
String printGlyphSet(
  TableGlyphSet set, {
  required String package,
  required String version,
  required String licence,
  required String digest,
}) {
  final lines = [
    ...printedHeader('glyphs.json', digest: digest),
    '//',
    '// The markup is that of icons from Lucide, read from $package at version',
    "// $version, and carries the licences `sdk/elements/NOTICE` reproduces:",
    '//',
    for (final line in licence.split('\n')) line.isEmpty ? '//' : '// $line',
    '',
    "import '../icons/contracts/glyph_set.dart';",
    "import '../icons/contracts/glyph_set_paint.dart';",
    '',
    ...docLines(
      'The ${set.key} set of the contract\'s glyph table, drawn from $package '
      '$version: ${set.glyphs.length} glyphs, by name. `GlyphSet.${set.key}` '
      'publishes it.',
    ),
    ...layOut(
      DartNode.group('GlyphSet.drawable(', [
        DartEntry(DartNode.atom(dartString(set.key)), lead: 'name: '),
        DartEntry(DartNode.atom('GlyphSetPaint.${set.paint}'), lead: 'paint: '),
        DartEntry(
          DartNode.atom(dartNumber(set.strokeWidth)),
          lead: 'strokeWidth: ',
        ),
        DartEntry(DartNode.atom(dartNumber(set.viewBox)), lead: 'viewBox: '),
        DartEntry(
          DartNode.group('{', [
            for (final (name, markup) in set.glyphs)
              DartEntry(
                DartNode.atom(dartString(markup)),
                lead: '${dartString(name)}: ',
              ),
          ], '}'),
          lead: 'markup: ',
        ),
      ], ')'),
      lead: 'const GlyphSet ${set.key}GlyphSet = ',
      tail: ';',
    ),
  ];
  return '${lines.join('\n')}\n';
}

/// `artwork_drawings.dart`, which prints the table's drawings as
/// `artworkDrawings`.
String printArtwork(GlyphsTable table, {required String digest}) {
  final lines = [
    ...printedHeader('glyphs.json', digest: digest),
    '',
    if (table.paintsGradient)
      "import '../icons/contracts/drawing_gradient.dart';",
    if (table.paintsGradient)
      "import '../icons/contracts/drawing_gradient_stop.dart';",
    "import '../icons/contracts/drawing_paint.dart';",
    if (table.castsShadow) "import '../icons/contracts/drawing_shadow.dart';",
    "import '../icons/contracts/glyph_drawing.dart';",
    "import '../icons/contracts/painted_shape.dart';",
    if (table.paintsHex) "import '../style/contracts/hex_color.dart';",
    '',
    ...docLines(
      "Mountaya's own drawings the contract's glyph table carries, by the name "
      'it gives each. `GlyphDrawing.artwork` publishes them.',
    ),
    ...layOut(
      DartNode.group('{', [
        for (final drawing in table.drawings)
          DartEntry(drawing.node, lead: '${dartString(drawing.name)}: '),
      ], '}'),
      lead: 'const Map<String, GlyphDrawing> artworkDrawings = ',
      tail: ';',
    ),
  ];
  return '${lines.join('\n')}\n';
}
