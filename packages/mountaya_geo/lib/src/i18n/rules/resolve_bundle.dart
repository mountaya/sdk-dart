import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import '../contracts/word_bundle.dart';
import '../contracts/word_overrides.dart';
import 'is_prototype_member_name.dart';

/// The words [bundle] resolves to for [language] (`geo.i18n.bundle-resolution`).
///
/// It folds three layers, innermost first:
///
/// 1. the base, the translation for the language: one the host handed over
///    among [handedOver] ahead of one the bundle carries, and the bundle's
///    English where neither stands, so a surface in a language nobody
///    translated reads English rather than nothing;
/// 2. the bundle's partial layer for the language, so a language partly
///    translated reads its own words where it has them;
/// 3. the consumer's [overrides], keyed by section for whichever language is
///    selected, or keyed by language and folded for that language alone.
///
/// A word is a leaf and replaces, a list replaces too, and two sections merge,
/// at any depth; a word written `null` is a word left out, so the one beneath
/// it stands. A layer that changes no word folds nothing, and the answer is
/// then the very tree beneath it.
Map<String, Object?> resolveBundle(
  WordBundle bundle, {
  rest_schema.Language language = rest_schema.Language.en,
  WordOverrides? overrides,
  Map<rest_schema.Language, Map<String, Object?>> handedOver = const {},
}) {
  final base =
      handedOver[language] ?? bundle.translations[language] ?? bundle.english;
  final layers = [?bundle.partial[language], ?overrides?.wordsFor(language)];
  var resolved = base;
  for (final layer in layers) {
    if (!_changesNothing(resolved, layer)) {
      resolved = _foldOnto(resolved, layer);
    }
  }
  return resolved;
}

/// Whether folding [patch] onto [base] would change no word.
bool _changesNothing(Map<String, Object?> base, Map<String, Object?> patch) {
  for (final MapEntry(:key, :value) in patch.entries) {
    if (value == null || isPrototypeMemberName(key)) continue;
    final held = base[key];
    if (geoEquals(held, value)) continue;
    if (held is Map<String, Object?> &&
        value is Map<String, Object?> &&
        _changesNothing(held, value)) {
      continue;
    }
    return false;
  }
  return true;
}

/// [base] with each word and section [patch] states folded on.
Map<String, Object?> _foldOnto(
  Map<String, Object?> base,
  Map<String, Object?> patch,
) {
  final section = Map<String, Object?>.of(base);
  for (final MapEntry(:key, :value) in patch.entries) {
    if (value == null || isPrototypeMemberName(key)) continue;
    final current = section[key];
    section[key] =
        current is Map<String, Object?> && value is Map<String, Object?>
        ? _foldOnto(current, value)
        : value;
  }
  return Map.unmodifiable(section);
}
