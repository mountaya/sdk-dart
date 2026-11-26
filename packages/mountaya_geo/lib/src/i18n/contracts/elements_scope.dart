import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import '../../icons/contracts/glyph_set.dart';
import '../rules/resolve_bundle.dart';
import 'word_bundle.dart';

/// What every element under one scope reads (`geo.i18n.nested-scope`): the
/// language its words are in, the locale its figures are written in, the words
/// themselves, resolved for that language, and the two glyph sets, the one its
/// controls draw with and the one the places it marks are drawn with.
///
/// [standard] is the scope outside every statement: English, written in the
/// locale `en`, with the elements' own words and the bundled glyph sets. A
/// nested scope is `scopeOf` the scope around it and what it states, which is
/// how a composition carries one into an element.
///
/// Its constructor is internal, so a member the contract adds breaks no caller:
/// a scope is [standard], or a scope nested in it. Two are equal where they
/// hold the same, the words compared member by member.
final class ElementsScope {
  /// Creates a scope of what is given, as `scopeOf` does.
  @internal
  const ElementsScope({
    required this.language,
    required this.locale,
    required this.words,
    required this.controlGlyphs,
    required this.markerGlyphs,
  });

  /// The scope outside every statement: English, the locale `en`, the
  /// elements' own words, the bundled control set and the bundled marker set.
  static final ElementsScope standard = ElementsScope(
    language: rest_schema.Language.en,
    locale: 'en',
    words: resolveBundle(WordBundle.elements),
    controlGlyphs: GlyphSet.control,
    markerGlyphs: GlyphSet.marker,
  );

  /// The language the scope's words are in.
  final rest_schema.Language language;

  /// The language tag a number, a date and a moment are written in, such as
  /// `fr-CH`.
  final String locale;

  /// The scope's words, by section, resolved for [language] from the elements'
  /// own with the overrides folded on (`resolveBundle`).
  final Map<String, Object?> words;

  /// The glyph set the scope's controls draw with.
  final GlyphSet controlGlyphs;

  /// The glyph set the places the scope's elements mark are drawn with.
  final GlyphSet markerGlyphs;

  /// The word the scope reads at [path], its section and its key joined by
  /// dots, `controls.zoomIn`.
  ///
  /// It is the scope's own where it is text, else the English word of the
  /// elements' own words, which hold every key, where an override left text
  /// out, and the path itself where neither holds text, so an element never
  /// draws a blank where a word belongs.
  String word(String path) =>
      _textAt(path, words) ??
      _textAt(path, WordBundle.elements.english) ??
      path;

  @override
  bool operator ==(Object other) =>
      other is ElementsScope &&
      other.language == language &&
      other.locale == locale &&
      geoEquals(other.words, words) &&
      other.controlGlyphs == controlGlyphs &&
      other.markerGlyphs == markerGlyphs;

  @override
  int get hashCode => Object.hash(
    language,
    locale,
    geoHash(words),
    controlGlyphs,
    markerGlyphs,
  );

  @override
  String toString() =>
      'ElementsScope(language: $language, locale: $locale, '
      'controlGlyphs: ${controlGlyphs.name}, '
      'markerGlyphs: ${markerGlyphs.name})';
}

/// The text [words] holds at the dotted [path], or `null` where it holds none
/// there.
String? _textAt(String path, Map<String, Object?> words) {
  final keys = path.split('.');
  Object? node = words;
  for (final key in keys) {
    if (node is! Map<String, Object?>) return null;
    node = node[key];
  }
  return node is String ? node : null;
}
