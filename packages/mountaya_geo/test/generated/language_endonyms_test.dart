import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

void main() {
  test("each label language's endonym is the table's, and no other", () {
    final table = _table('words.json');
    if (table == null) return markTestSkipped(_absent);

    expect(languageEndonyms, table['endonyms']);
    expect(languageEndonyms.keys, containsAll(labelLanguages));
  });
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
