import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../icons/contracts/glyph_set.dart';
import 'word_overrides.dart';

/// What a nested elements scope states (`geo.i18n.nested-scope`): every member
/// optional, and one it leaves `null` is the scope around it's (`scopeOf`).
///
/// Two are equal where they state the same.
final class ElementsScopeStatement {
  /// Creates the statement of what is given.
  const ElementsScopeStatement({
    this.language,
    this.locale,
    this.words,
    this.controlGlyphs,
    this.markerGlyphs,
  });

  /// The language the scope's words are in, or `null` for the scope around
  /// it's.
  final rest_schema.Language? language;

  /// The language tag the scope's figures are written in, such as `fr-CH`, or
  /// `null` for the one its language reads in: the scope around it's, or a
  /// language it states in its place.
  final String? locale;

  /// The scope's own words, keyed by section or by language as a bundle's
  /// overrides are, or `null` for none of its own.
  final WordOverrides? words;

  /// The glyph set the scope's controls draw with, or `null` for the scope
  /// around it's.
  ///
  /// It never stands in for the marker set.
  final GlyphSet? controlGlyphs;

  /// The glyph set the places the scope's elements mark are drawn with, or
  /// `null` for the scope around it's.
  final GlyphSet? markerGlyphs;

  @override
  bool operator ==(Object other) =>
      other is ElementsScopeStatement &&
      other.language == language &&
      other.locale == locale &&
      other.words == words &&
      other.controlGlyphs == controlGlyphs &&
      other.markerGlyphs == markerGlyphs;

  @override
  int get hashCode =>
      Object.hash(language, locale, words, controlGlyphs, markerGlyphs);

  @override
  String toString() =>
      'ElementsScopeStatement(language: $language, locale: $locale, '
      'words: $words, controlGlyphs: ${controlGlyphs?.name}, '
      'markerGlyphs: ${markerGlyphs?.name})';
}
