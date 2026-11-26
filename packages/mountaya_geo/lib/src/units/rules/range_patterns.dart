import '../../format/rules/primary_language.dart';

/// How one language writes a range of two numbers and an approximate number,
/// for `formatAltitudeRange`: `{0}` and `{1}` stand for the numbers, each
/// written by `package:intl`.
///
/// `package:intl` formats no range, so the patterns are this table, the native
/// SDKs' value for value, beside the unit patterns, for the seven languages the
/// contract's `Locales` is keyed by: CLDR 48's range and approximately
/// patterns, as ICU 78 carries them and as `Intl.NumberFormat`'s `formatRange`
/// writes them. The separator is an en dash in English, French and German, a
/// hyphen-minus in Spanish, Italian and Chinese and a wave dash in Japanese,
/// and the approximation a tilde, U+2243 in French, U+2248 in German and U+7D04
/// in Japanese.
final class RangePatterns {
  /// The patterns of one language.
  const RangePatterns({required this.range, required this.approximately});

  /// A range from `{0}` to `{1}`.
  final String range;

  /// A number `{0}`, approximately.
  final String approximately;
}

/// The English row, which a language outside the table writes.
const RangePatterns _english = RangePatterns(
  range: '{0}–{1}',
  approximately: '~{0}',
);

/// The table, by primary language subtag.
const Map<String, RangePatterns> _rangePatternsByLanguage = {
  'de': RangePatterns(range: '{0}–{1}', approximately: '≈{0}'),
  'en': _english,
  'es': RangePatterns(range: '{0}-{1}', approximately: '~{0}'),
  'fr': RangePatterns(range: '{0}–{1}', approximately: '≃{0}'),
  'it': RangePatterns(range: '{0}-{1}', approximately: '~{0}'),
  'ja': RangePatterns(range: '{0}～{1}', approximately: '約{0}'),
  'zh': RangePatterns(range: '{0}-{1}', approximately: '~{0}'),
};

/// The range and approximately patterns of [language], read by its primary
/// subtag without regard to case as `unitPatterns` reads it, English for a
/// language the table holds none for.
RangePatterns rangePatterns(String language) =>
    _rangePatternsByLanguage[primaryLanguage(language)] ?? _english;
