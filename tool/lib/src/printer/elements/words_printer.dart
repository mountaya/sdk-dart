import 'dart_layout.dart';
import 'elements_table_exception.dart';
import 'printed_header.dart';
import 'table_reading.dart';

/// CLDR's plural categories, the keys a counted word's forms take.
const Set<String> _pluralCategories = {
  'zero',
  'one',
  'two',
  'few',
  'many',
  'other',
};

/// The members `words.json` may hold.
const Set<String> _wordsMembers = {'endonyms', 'languages'};

/// `elements_word_bundle.dart`, which prints `words.json`'s languages as the
/// bundle `WordBundle.elements` publishes, refusing a word that is no string,
/// counted word or section, a language no wire spells, and a table with no
/// English.
String printWordBundle(Object? json, {required String digest}) {
  final members = tableMembers(json, 'words.json', allowed: _wordsMembers);
  final languages = tableMembers(
    members['languages'] ??
        (throw const ElementsTableException(
          'sdk/elements/words.json carries no `languages`',
        )),
    'words.json `languages`',
  );
  if (!languages.containsKey('en')) {
    throw const ElementsTableException(
      'sdk/elements/words.json carries no English, which every language falls '
      'back to',
    );
  }
  for (final code in languages.keys) {
    checkLanguage(code, 'words.json `languages`');
  }
  final translated = [
    for (final code in languages.keys)
      if (code != 'en') code,
  ];
  final bundle = DartNode.group('WordBundle(', [
    DartEntry(DartNode.atom(_wordsName('en')), lead: 'english: '),
    if (translated.isNotEmpty)
      DartEntry(
        DartNode.group('{', [
          for (final code in translated)
            DartEntry(
              DartNode.atom(_wordsName(code)),
              lead: '${_languageKey(code)}: ',
            ),
        ], '}'),
        lead: 'translations: ',
      ),
  ], ')');
  final lines = [
    ...printedHeader('words.json', digest: digest),
    '',
    "import 'package:mountaya_client/rest_schema.dart' as rest_schema;",
    '',
    "import '../i18n/contracts/word_bundle.dart';",
    '',
    ...docLines(
      "The words the elements put on screen, by section, as the contract's "
      'words table holds them: English, which every language falls back to, '
      'and the translations it carries '
      '(${translated.isEmpty ? 'none' : translated.join(', ')}). A word is a '
      'string, a template a string holding `{name}` placeholders, and a '
      "counted word a map of the forms CLDR's plural rules name, `other` among "
      'them. `WordBundle.elements` publishes it, and a consumer\'s own words '
      'are folded over it by `resolveBundle`.',
    ),
    ...layOut(
      bundle,
      lead: 'const WordBundle elementsWordBundle = ',
      tail: ';',
    ),
  ];
  for (final MapEntry(key: code, value: tree) in languages.entries) {
    lines
      ..add('')
      ..addAll(docLines("The elements' words in the language `$code`."))
      ..addAll(
        layOut(
          _section(tree, code),
          lead: 'const Map<String, Object?> ${_wordsName(code)} = ',
          tail: ';',
        ),
      );
  }
  return '${lines.join('\n')}\n';
}

/// `language_endonyms.dart`, which prints `words.json`'s endonyms as
/// `languageEndonyms`, refusing a language no wire spells and a name that is
/// no string.
String printLanguageEndonyms(Object? json, {required String digest}) {
  final members = tableMembers(json, 'words.json', allowed: _wordsMembers);
  final endonyms = tableMembers(
    members['endonyms'] ??
        (throw const ElementsTableException(
          'sdk/elements/words.json carries no `endonyms`',
        )),
    'words.json `endonyms`',
  );
  final entries = <DartEntry>[];
  for (final MapEntry(key: code, value: name) in endonyms.entries) {
    checkLanguage(code, 'words.json `endonyms`');
    if (name is! String) {
      throw ElementsTableException(
        'sdk/elements/words.json `endonyms.$code` is ${kindOf(name)}, where a '
        'name stands',
      );
    }
    entries.add(
      DartEntry(
        DartNode.atom(dartString(name)),
        lead: '${_languageKey(code)}: ',
      ),
    );
  }
  final lines = [
    ...printedHeader('words.json', digest: digest),
    '',
    "import 'package:mountaya_client/rest_schema.dart' as rest_schema;",
    '',
    ...docLines(
      "Each label language's name in its own tongue, keyed by REST's "
      '`Language`, the same whatever language the reader reads: a French '
      'reader picking German reads `Deutsch`.',
    ),
    ...layOut(
      DartNode.group('{', entries, '}'),
      lead: 'const Map<rest_schema.Language, String> languageEndonyms = ',
      tail: ';',
    ),
  ];
  return '${lines.join('\n')}\n';
}

/// The key a printed map writes for the language [code], REST's `Language`
/// spelled as the wire spells it, so a language the contract's model names no
/// constant for prints all the same.
String _languageKey(String code) => 'rest_schema.Language(${dartString(code)})';

String _wordsName(String code) =>
    '_words${code.substring(0, 1).toUpperCase()}${code.substring(1)}';

/// The section [json] read at [path], each member a word, a counted word or a
/// section.
DartNode _section(Object? json, String path) {
  if (json is! Map<String, Object?>) {
    throw ElementsTableException(
      'sdk/elements/words.json `$path` is ${kindOf(json)}: a word is a string, '
      'a counted word or a section',
    );
  }
  final entries = <DartEntry>[];
  for (final MapEntry(:key, :value) in json.entries) {
    if (key == '//') continue;
    final place = '$path.$key';
    if (key.isEmpty) {
      throw ElementsTableException(
        'sdk/elements/words.json `$path` holds a member with no name',
      );
    }
    final lead = '${dartString(key)}: ';
    switch (value) {
      case final String word:
        entries.add(DartEntry(DartNode.atom(dartString(word)), lead: lead));
      case final Map<String, Object?> inner:
        _checkCounted(inner, place);
        entries.add(DartEntry(_section(inner, place), lead: lead));
      default:
        throw ElementsTableException(
          'sdk/elements/words.json `$place` is ${kindOf(value)}: a word is a '
          'string, a counted word or a section',
        );
    }
  }
  return DartNode.group('{', entries, '}');
}

/// Refuses [inner], read at [place], where it names a plural form and is no
/// counted word: a counted word's keys are CLDR's categories alone, `other`
/// among them, each a string.
void _checkCounted(Map<String, Object?> inner, String place) {
  final keys = [
    for (final key in inner.keys)
      if (key != '//') key,
  ];
  if (!keys.any(_pluralCategories.contains)) return;
  final counted =
      keys.every(_pluralCategories.contains) &&
      keys.contains('other') &&
      keys.every((key) => inner[key] is String);
  if (!counted) {
    throw ElementsTableException(
      'sdk/elements/words.json `$place` names a plural form and is no counted '
      "word: a counted word's keys are CLDR's categories alone, `other` among "
      'them',
    );
  }
}
