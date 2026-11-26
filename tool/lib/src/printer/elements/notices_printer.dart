import 'elements_table_exception.dart';
import 'glyphs_table.dart';
import 'glyphs_printer.dart';

/// The licences [notice], `sdk/elements/NOTICE`, carries, from its first, the
/// ISC licence, to its end; refused where it carries no ISC and MIT licence.
String licenceOf(String notice) {
  final start = notice.indexOf('ISC License');
  if (start < 0 || !notice.contains('The MIT License')) {
    throw const ElementsTableException(
      'sdk/elements/NOTICE carries no ISC and MIT licence to reproduce',
    );
  }
  var licence = notice.substring(start).replaceAll('\r\n', '\n');
  while (licence.endsWith('\n')) {
    licence = licence.substring(0, licence.length - 1);
  }
  return licence;
}

/// Where the glyph sets are printed, from the repository's root.
const String generatedDirectory = 'packages/mountaya_geo/lib/src/generated';

/// The third-party notices of the directory at [directory], relative to the
/// repository's root, `''` for the root itself: where the markup is printed,
/// then the licences the glyph table carries, verbatim.
String printNotices(
  GlyphsTable table,
  String licence, {
  required String directory,
}) {
  final owner = directory.isEmpty ? 'sdk-dart' : directory.split('/').last;
  final title = 'Third-party licences in $owner';
  final heading = '${table.package} (v${table.version})';
  final files = [
    for (final set in table.sets)
      '  ${_relative('$generatedDirectory/${glyphSetFile(set)}', directory)}',
  ];
  final drawn = directory == 'packages/mountaya_elements_flutter'
      ? [
          'The glyph sets this package draws with are those mountaya_geo',
          'publishes, which hold the markup of icons from Lucide, printed from',
          "the glyph table of mountaya/schemas into mountaya_geo's",
        ]
      : [
          'The glyph sets mountaya_geo publishes hold the markup of icons from',
          'Lucide, printed from the glyph table of mountaya/schemas into',
        ];
  return [
    title,
    '=' * title.length,
    '',
    heading,
    '-' * heading.length,
    ...drawn,
    '',
    ...files,
    '',
    'each carrying the licences below too: the ISC licence for Lucide, and the',
    'MIT licence for the icons Lucide derives from Feather, which it lists.',
    '',
    licence,
    '',
  ].join('\n');
}

/// [path], relative to the repository's root, as the notices of [directory]
/// name it: whole at the root, and from `mountaya_geo`'s own directory in a
/// package, which is published alone.
String _relative(String path, String directory) =>
    directory.isEmpty ? path : path.substring('packages/mountaya_geo/'.length);
