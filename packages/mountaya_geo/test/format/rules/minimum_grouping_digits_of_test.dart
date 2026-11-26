import 'package:intl/number_symbols_data.dart';
import 'package:mountaya_geo/src/format/rules/minimum_grouping_digits_of.dart';
import 'package:test/test.dart';

void main() {
  // CLDR 48's `minimumGroupingDigits` where they are not 1, as ICU 78 carries
  // them and `sdk-kotlin`'s `minimumGroupingDigitsOf` holds them.
  const byLanguage = {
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

  test('a locale is read by its language, in any case', () {
    for (final MapEntry(key: language, value: digits) in byLanguage.entries) {
      expect(minimumGroupingDigitsOf(language), digits, reason: language);
      expect(
        minimumGroupingDigitsOf(language.toUpperCase()),
        digits,
        reason: language,
      );
    }
    expect(minimumGroupingDigitsOf('en'), 1);
    expect(minimumGroupingDigitsOf('de-DE'), 1);
    expect(minimumGroupingDigitsOf('pt'), 1);
    expect(minimumGroupingDigitsOf('ru'), 1);
  });

  test('a region CLDR gives a minimum of its own wins over its language', () {
    for (final region in [
      '419',
      'AR',
      'BO',
      'BR',
      'BZ',
      'CL',
      'CO',
      'CR',
      'CU',
      'DO',
      'EC',
      'GT',
      'HN',
      'MX',
      'NI',
      'PA',
      'PE',
      'PR',
      'PY',
      'SV',
      'US',
      'UY',
      'VE',
    ]) {
      expect(minimumGroupingDigitsOf('es-$region'), 1, reason: region);
    }
    for (final region in [
      'CH',
      'CV',
      'GQ',
      'GW',
      'LU',
      'MO',
      'MZ',
      'PT',
      'ST',
      'TL',
    ]) {
      expect(minimumGroupingDigitsOf('pt-$region'), 2, reason: region);
    }
    expect(minimumGroupingDigitsOf('ru-UA'), 2);
    expect(minimumGroupingDigitsOf('es-ES'), 2);
    expect(minimumGroupingDigitsOf('pt-BR'), 1);
    expect(minimumGroupingDigitsOf('ru-RU'), 1);
    expect(minimumGroupingDigitsOf('it-CH'), 2);
  });

  test('the region is read past a script, in any case and through an '
      'underscore, and never from an extension or a private use', () {
    expect(minimumGroupingDigitsOf('es-Latn-AR'), 1);
    expect(minimumGroupingDigitsOf('es_ar'), 1);
    expect(minimumGroupingDigitsOf('es-AR-u-nu-latn'), 1);
    expect(minimumGroupingDigitsOf('es-u-rg-arzzzz'), 2);
    expect(minimumGroupingDigitsOf('es-x-ar'), 2);
  });

  test('a value that is no language tag groups from 1,000', () {
    expect(minimumGroupingDigitsOf(''), 1);
    expect(minimumGroupingDigitsOf('es AR'), 1);
  });

  test('every locale `package:intl` carries number symbols for answers as '
      'CLDR states it', () {
    // The locales of 2 among the 118 `package:intl` 0.20.3 carries.
    const fromTwoDigits = {
      'be',
      'bg',
      'es',
      'es_ES',
      'et',
      'hu',
      'hy',
      'it',
      'it_CH',
      'ka',
      'lv',
      'pl',
      'pt_PT',
      'sl',
      'sq',
    };
    for (final locale in numberFormatSymbols.keys) {
      expect(
        minimumGroupingDigitsOf(locale),
        fromTwoDigits.contains(locale) ? 2 : 1,
        reason: locale,
      );
    }
  });
}
