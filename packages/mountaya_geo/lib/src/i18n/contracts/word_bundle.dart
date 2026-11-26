import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../generated/elements_word_bundle.dart';
import '../../geodesy/rules/geo_equals.dart';

/// The words a surface reads, as the tree a bundle's JSON writes them: a word
/// is a string leaf, and a section a `Map<String, Object?>` of words and
/// sections.
///
/// [english] is the words every language falls back to, so a bundle always
/// holds them. [translations] are the other languages the bundle carries, each
/// a whole set of words, and [partial] the languages it carries only some words
/// for, each folded over the language's base. A language is keyed by REST's
/// `Language`, as the scope and `resolveBundle` take one, `Language.fr`. A
/// translation keyed English stands ahead of [english], as a translation of any
/// language stands ahead of the fallback.
///
/// Two are equal where they hold the same words.
final class WordBundle {
  /// Creates the bundle of [english] words, with the [translations] and the
  /// [partial] layers it carries.
  const WordBundle({
    required this.english,
    this.translations = const {},
    this.partial = const {},
  });

  /// The words the elements put on screen, by section, as the contract's words
  /// table holds them: English, which every language falls back to, and every
  /// translation the table carries.
  ///
  /// A word is a string, a template a string holding `{name}` placeholders, and
  /// a counted word a map of the forms CLDR's plural rules name, `other` among
  /// them. A consumer's own words are folded over them by `resolveBundle`.
  static const WordBundle elements = elementsWordBundle;

  /// The English words, the base of every language with no translation of its
  /// own.
  final Map<String, Object?> english;

  /// The translations the bundle carries, keyed by language.
  final Map<rest_schema.Language, Map<String, Object?>> translations;

  /// The words the bundle carries for a language beside its base, keyed by
  /// language.
  final Map<rest_schema.Language, Map<String, Object?>> partial;

  @override
  bool operator ==(Object other) =>
      other is WordBundle &&
      geoEquals(other.english, english) &&
      geoEquals(other.translations, translations) &&
      geoEquals(other.partial, partial);

  @override
  int get hashCode =>
      Object.hash(geoHash(english), geoHash(translations), geoHash(partial));

  @override
  String toString() =>
      'WordBundle(english: $english, translations: $translations, '
      'partial: $partial)';
}
