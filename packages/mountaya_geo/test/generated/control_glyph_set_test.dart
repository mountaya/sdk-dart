import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  test("the control set is the table's glyph for glyph, and can be drawn", () {
    final table = _table('glyphs.json');
    if (table == null) return markTestSkipped(_absent);
    _holdSet(GlyphSet.control, table['control']);
  });
}

/// Holds [printed] to the set [json] the glyph table writes.
void _holdSet(GlyphSet printed, Object? json) {
  final expected = json as Map<String, Object?>;
  final glyphs = [
    for (final glyph in expected['glyphs'] as List<Object?>)
      glyph as Map<String, Object?>,
  ];

  expect(printed.paint.name, expected['paint']);
  expectAgrees(printed.strokeWidth, expected['strokeWidth']);
  expectAgrees(printed.viewBox, expected['viewBox']);
  expect(printed.markup.length, glyphs.length);
  for (final glyph in glyphs) {
    final name = glyph['name'] as String;
    expect(printed.markup[name], glyph['markup'], reason: name);
  }
  expect(
    GlyphSet.of(
      printed.name,
      printed.paint,
      strokeWidth: printed.strokeWidth,
      viewBox: printed.viewBox,
      markup: printed.markup,
    ),
    printed,
  );
}

/// The table `sdk/elements/[file]` of the contract checkout, or `null` where
/// none is found, which a run that requires the checkout refuses.
Map<String, Object?>? _table(String file) {
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    if (ContractCheckout.isRequired) fail('the schemas checkout is absent');
    return null;
  }
  final separator = Platform.pathSeparator;
  final path = '${checkout.sdk}${separator}elements$separator$file';
  return jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
}

/// The reason a test that reads a table is skipped where no checkout is found.
const String _absent = 'the schemas checkout is absent';
