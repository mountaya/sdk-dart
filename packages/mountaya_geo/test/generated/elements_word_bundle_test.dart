import 'dart:convert';
import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// The words `mountaya_geo` publishes against the contract checkout's words
/// table: every word the table holds is printed, as the table writes it, and
/// nothing else is.
///
/// A printer that dropped a section would compile and draw the elements a
/// little wrong in no other test's sight.
void main() {
  test(
    'the words are the table word for word in every language it carries',
    () {
      final table = _table('words.json');
      if (table == null) return markTestSkipped(_absent);
      final languages = table['languages'] as Map<String, Object?>;
      final bundle = WordBundle.elements;

      expect(bundle.translations.length + 1, languages.length);
      expect(bundle.partial, isEmpty);
      for (final MapEntry(key: code, value: words) in languages.entries) {
        final printed = code == 'en'
            ? bundle.english
            : bundle.translations[code] ?? fail('no words in `$code`');
        final expected = _described(words);
        expectAgrees(printed, expected, reason: code);
        expect(
          _paths(expected).length,
          greaterThanOrEqualTo(150),
          reason: code,
        );
      }
    },
  );

  test('every word stands in every language under the same keys', () {
    final english = _paths(WordBundle.elements.english);

    expect(WordBundle.elements.translations, isNotEmpty);
    for (final MapEntry(key: code, value: words)
        in WordBundle.elements.translations.entries) {
      expect(_paths(words), english, reason: code);
    }
  });
}

/// [tree] with every description, a `//` member, left out, as the printer
/// leaves it out.
Object? _described(Object? tree) => switch (tree) {
  final Map<String, Object?> section => {
    for (final MapEntry(:key, :value) in section.entries)
      if (key != '//') key: _described(value),
  },
  _ => tree,
};

/// Every word of [tree] by its path, `controls.close`, a counted word's forms
/// each a path of their own.
List<String> _paths(Object? tree, [String path = '']) => switch (tree) {
  final Map<String, Object?> section => [
    for (final MapEntry(:key, :value) in section.entries)
      ..._paths(value, path.isEmpty ? key : '$path.$key'),
  ],
  _ => [path],
};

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
