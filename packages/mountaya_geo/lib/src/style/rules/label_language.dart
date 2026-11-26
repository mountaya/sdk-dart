import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'ascii_lowercase.dart';

/// The languages a map labels in, the ones the contract's `Locales` is keyed
/// by, each a `name:{language}` field of the base map's tiles, spelled as the
/// wire spells them: English, French, Spanish, Italian, German, Chinese and
/// Japanese, English first as the one a tag naming none of them reads.
const List<rest_schema.Language> labelLanguages = [
  rest_schema.Language.en,
  rest_schema.Language.fr,
  rest_schema.Language.es,
  rest_schema.Language.it,
  rest_schema.Language.de,
  rest_schema.Language.zh,
  rest_schema.Language.ja,
];

/// The language a map labels in for a language [tag], spelled as the wire
/// spells it (`geo.style.label-language`).
///
/// The tag is read by its primary subtag, the run before the first hyphen or
/// underscore, compared whole and without regard to case against
/// [labelLanguages]. So `fr-CA`, `fr_CA` and `FR` label in French and
/// `zh-Hant-TW` in Chinese, while `frr` (North Frisian, compared whole and never
/// as a prefix), `pt-BR`, `und-FR`, `*`, the empty tag and no tag at all label
/// in English.
///
/// An underscore parts subtags as a hyphen does, which is how the API reads the
/// `Accept-Language` header it answers in, so a map's labels and the words the
/// API answers in are one language. The case is compared over the ASCII
/// letters, the only ones a language subtag is written in.
rest_schema.Language labelLanguage(String? tag) {
  if (tag == null) return labelLanguages.first;
  var end = 0;
  while (end < tag.length) {
    final unit = tag.codeUnitAt(end);
    if (unit == 0x2d || unit == 0x5f) break;
    end += 1;
  }
  final primary = asciiLowercase(tag.substring(0, end));
  return labelLanguages.contains(primary)
      ? rest_schema.Language(primary)
      : labelLanguages.first;
}
