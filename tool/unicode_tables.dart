/// Writes the four Unicode table files of `mountaya_geo`'s search topic from
/// the Unicode Character Database files of one version.
///
///     dart run unicode_tables.dart <ucd directory> <version> <rules directory>
///
/// The UCD directory holds `UnicodeData.txt` and `DerivedNormalizationProps.txt`
/// of the version, from `https://www.unicode.org/Public/<version>/ucd/`.
library;

import 'dart:io';

const int _width = 72;

void main(List<String> arguments) {
  final [ucd, version, out] = arguments;
  final decompositions = <int, List<int>>{};
  final classes = <int, int>{};
  final marks = <int>[];
  int? first;
  for (final line in File('$ucd/UnicodeData.txt').readAsLinesSync()) {
    final fields = line.split(';');
    final codePoint = int.parse(fields[0], radix: 16);
    final name = fields[1];
    if (name.endsWith(', First>')) {
      first = codePoint;
      continue;
    }
    final from = name.endsWith(', Last>') ? first ?? codePoint : codePoint;
    for (var each = from; each <= codePoint; each += 1) {
      if (fields[3] != '0') classes[each] = int.parse(fields[3]);
      if (fields[5].isNotEmpty && !fields[5].startsWith('<')) {
        decompositions[each] = [
          for (final part in fields[5].split(' ')) int.parse(part, radix: 16),
        ];
      }
      if (const {'Mn', 'Mc', 'Me'}.contains(fields[2])) marks.add(each);
    }
  }
  final excluded = <int>{};
  for (final raw in File(
    '$ucd/DerivedNormalizationProps.txt',
  ).readAsLinesSync()) {
    final line = raw.split('#').first.trim();
    if (line.isEmpty) continue;
    final parts = line.split(';').map((part) => part.trim()).toList();
    if (parts[1] != 'Full_Composition_Exclusion') continue;
    final range = parts[0].split('..');
    final low = int.parse(range.first, radix: 16);
    final high = int.parse(range.last, radix: 16);
    for (var each = low; each <= high; each += 1) {
      excluded.add(each);
    }
  }

  String hex(int value) => value.toRadixString(16);
  String span(int low, int high) =>
      low == high ? hex(low) : '${hex(low)}-${hex(high)}';

  final decompositionEntries = [
    for (final codePoint in decompositions.keys.toList()..sort())
      '${hex(codePoint)}${excluded.contains(codePoint) ? '!' : '>'}'
          '${decompositions[codePoint]?.map(hex).join(',')}',
  ];
  final classEntries = <String>[];
  final sortedClasses = classes.keys.toList()..sort();
  for (var index = 0; index < sortedClasses.length;) {
    final low = sortedClasses[index];
    var high = low;
    while (index + 1 < sortedClasses.length &&
        sortedClasses[index + 1] == high + 1 &&
        classes[sortedClasses[index + 1]] == classes[low]) {
      index += 1;
      high = sortedClasses[index];
    }
    classEntries.add('${span(low, high)}:${classes[low]}');
    index += 1;
  }
  final markEntries = <String>[];
  marks.sort();
  for (var index = 0; index < marks.length;) {
    final low = marks[index];
    var high = low;
    while (index + 1 < marks.length && marks[index + 1] == high + 1) {
      index += 1;
      high = marks[index];
    }
    markEntries.add(span(low, high));
    index += 1;
  }

  String literal(List<String> entries) {
    final lines = <String>[];
    var current = '';
    for (var index = 0; index < entries.length; index += 1) {
      final piece = entries[index] + (index < entries.length - 1 ? ' ' : '');
      if (current.isNotEmpty && current.length + piece.length > _width) {
        lines.add(current);
        current = '';
      }
      current += piece;
    }
    lines.add(current);
    return "${lines.map((line) => "    '$line'").join('\n')};";
  }

  File('$out/unicode_data_version.dart').writeAsStringSync('''
/// The version of the Unicode Character Database the search's fold reads
/// (`geo.search.highlight`), the same on every host.
///
/// Dart's core libraries carry no normaliser, and a platform's would differ by
/// host and by release, so the tables the fold reads are this repository's
/// own, extracted from `UnicodeData.txt` and `DerivedNormalizationProps.txt`
/// of this version and written as data (SPEC.md section 8):
/// `canonicalDecompositionTable`, `canonicalCombiningClassTable` and
/// `combiningMarkTable`. A character the version does not assign has no
/// decomposition, a combining class of 0 and no mark, as an older normaliser
/// reads it.
const String unicodeDataVersion = '$version';
''');
  File('$out/canonical_decomposition_table.dart').writeAsStringSync('''
/// Every canonical decomposition mapping the Unicode version the search's fold
/// pins states (`unicodeDataVersion`), field 5 of `UnicodeData.txt` with its
/// compatibility mappings left out, one level deep as the file writes it.
///
/// Each entry is a code point, then `>` where it composes again, or `!` where
/// it is in `Full_Composition_Exclusion` and never does, then the code points
/// it decomposes into, each in hexadecimal, separated by commas; entries are
/// separated by spaces, in code point order. The Hangul syllables are
/// decomposed by Unicode's arithmetic instead and are not listed.
const String canonicalDecompositionTable =
${literal(decompositionEntries)}
''');
  File('$out/canonical_combining_class_table.dart').writeAsStringSync('''
/// Every code point whose canonical combining class the Unicode version the
/// search's fold pins states other than 0 (`unicodeDataVersion`), field 3 of
/// `UnicodeData.txt`.
///
/// Each entry is a code point, or a range of them written `first-last` in
/// hexadecimal, then a colon and the class in decimal; entries are separated
/// by spaces, in code point order.
const String canonicalCombiningClassTable =
${literal(classEntries)}
''');
  File('$out/combining_mark_table.dart').writeAsStringSync('''
/// Every code point of general category M in the Unicode version the search's
/// fold pins (`unicodeDataVersion`): a nonspacing mark (Mn), a spacing one
/// (Mc) or an enclosing one (Me), field 2 of `UnicodeData.txt`.
///
/// Each entry is a code point, or a range of them written `first-last` in
/// hexadecimal; entries are separated by spaces, in code point order.
const String combiningMarkTable =
${literal(markEntries)}
''');
}
