import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/rules/label_language.dart';
import '../contracts/word_overrides.dart';

/// The shape of a consumer's override as JSON writes it, [words]: keyed by
/// language where every key is a language a map labels in, spelled as the wire
/// spells it (`fr`, never `FR` or `fr-CA`), and keyed by section where none is.
///
/// An empty override is keyed by section and changes nothing.
///
/// Every one of the seven languages is a language key, never only the ones a
/// bundle is translated into: `{'de': {...}}` over a bundle with no German is
/// German words, where read as sections it would be a section named `de`
/// folded onto English. No section of a bundle is named after a language.
///
/// `null`, the refusal, for an override naming a language and a section
/// together: one key decides the shape, so such an override's sections would be
/// folded in no language. A language whose words are not a map, `null` among
/// them, is a language left out.
WordOverrides? wordOverridesOf(Map<String, Object?> words) {
  final named = words.keys.where(labelLanguages.contains).length;
  if (named == 0) return WordOverrides.bySection(words);
  if (named != words.length) return null;
  return WordOverrides.byLanguage({
    for (final MapEntry(:key, :value) in words.entries)
      if (value is Map<String, Object?>) rest_schema.Language(key): value,
  });
}
