import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';

/// A consumer's own words, folded over a bundle's last: keyed by section, for
/// whichever language is selected, or keyed by language, for that language
/// alone.
///
/// It is one shape or the other, never both, so an override read from JSON is
/// classified by `wordOverridesOf`, which refuses one naming a language and a
/// section together. Two are equal where they are the same shape and hold the
/// same words.
final class WordOverrides {
  /// Words for the selected language, keyed by section as the bundle's are.
  const WordOverrides.bySection(Map<String, Object?> this.sections)
    : languages = null;

  /// Words per language, keyed by the language, each language's sections under
  /// it.
  const WordOverrides.byLanguage(
    Map<rest_schema.Language, Map<String, Object?>> this.languages,
  ) : sections = null;

  /// The words keyed by section, or `null` where they are keyed by language.
  ///
  /// Geo's own read, as `resolveBundle` folds them.
  @internal
  final Map<String, Object?>? sections;

  /// The words keyed by language, or `null` where they are keyed by section.
  ///
  /// Geo's own read, as `resolveBundle` folds them.
  @internal
  final Map<rest_schema.Language, Map<String, Object?>>? languages;

  /// The words folded for [language]: the sections whatever the language, or
  /// the ones keyed by [language], `null` where none is.
  ///
  /// Geo's own read, as `resolveBundle` folds them.
  @internal
  Map<String, Object?>? wordsFor(rest_schema.Language language) =>
      sections ?? languages?[language];

  @override
  bool operator ==(Object other) =>
      other is WordOverrides &&
      geoEquals(other.sections, sections) &&
      geoEquals(other.languages, languages);

  @override
  int get hashCode => Object.hash(geoHash(sections), geoHash(languages));

  @override
  String toString() => sections == null
      ? 'WordOverrides.byLanguage($languages)'
      : 'WordOverrides.bySection($sections)';
}
