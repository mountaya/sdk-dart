import 'language_tag.dart';

/// CLDR 48's minimum grouping digits by language, as ICU 78 carries them,
/// where they are not 1: a language of 2 writes no grouping separator under
/// 10,000, and one of 3 none under 100,000.
const Map<String, int> _byLanguage = {
  'be': 2,
  'bg': 2,
  'ee': 3,
  'es': 2,
  'et': 2,
  'hu': 2,
  'hy': 2,
  'ia': 2,
  'ie': 2,
  'it': 2,
  'ka': 2,
  'lv': 2,
  'pl': 2,
  'sl': 2,
  'sq': 2,
};

/// The regions whose locale writes another minimum than its language's, by
/// language and region: Latin American Spanish groups 1234 where Spanish does
/// not, Portugal's Portuguese and the locales that follow it group none under
/// 10,000 where Brazil's does, and so does Ukraine's Russian.
final Map<String, int> _byRegion = {
  for (final region
      in '419 AR BO BR BZ CL CO CR CU DO EC GT HN MX NI PA PE PR PY SV US UY VE'
          .split(' '))
    'es-$region': 1,
  for (final region in 'CH CV GQ GW LU MO MZ PT ST TL'.split(' '))
    'pt-$region': 2,
  'ru-UA': 2,
};

/// A region subtag: two letters, or three digits.
final RegExp _region = RegExp(r'^(?:[A-Za-z]{2}|[0-9]{3})$');

/// The fewest digits the first group of a grouped number holds for a reader of
/// [locale], a BCP 47 language tag: CLDR's minimum grouping digits, as ICU
/// writes a number with them, `package:intl` carrying the symbols and not this
/// figure.
///
/// Most locales group from 1,000, so 1234 is `1,234` in English; Spanish,
/// Italian, Polish and a dozen more group from 10,000, so 1234 is `1234` and
/// 12,345 `12.345` in Spanish; Ewe groups from 100,000.
///
/// The locale is read by its language and its region, its script and
/// extensions aside, the region first where CLDR gives it a minimum of its
/// own, `es-AR` grouping from 1,000 where `es` groups from 10,000, whether or
/// not `package:intl` carries the region's symbols, as `sdk-kotlin` reads it.
/// An underscore parts subtags as a hyphen does, and a locale CLDR names
/// neither way, or a value that is no language tag, groups from 1,000.
int minimumGroupingDigitsOf(String locale) {
  final subtags = languageTag(locale).split('-');
  final language = subtags.first.toLowerCase();
  // The region follows any script of four letters and comes before the first
  // singleton, which opens an extension (`-u-nu-arab`) or a private use whose
  // subtags name no region.
  for (final subtag in subtags.skip(1)) {
    if (subtag.length == 1) break;
    if (!_region.hasMatch(subtag)) continue;
    final byRegion = _byRegion['$language-${subtag.toUpperCase()}'];
    if (byRegion != null) return byRegion;
    break;
  }
  return _byLanguage[language] ?? 1;
}
