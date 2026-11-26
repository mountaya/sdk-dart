import 'package:intl/intl.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  // CONTRACT-GAPS, `geo.format.locale-services`: one case names
  // `maximumFractionDigits`, and none says what a number takes without it.
  test('a number given no fraction digits takes its locale\'s own default, '
      'three in every locale the data holds', () {
    for (final locale in numberFormatSymbols.keys) {
      expect(
        NumberFormat.decimalPattern(locale).maximumFractionDigits,
        3,
        reason: locale,
      );
    }
    expect(formatNumber(1.23456, 'en-US'), '1.235');
    expect(formatNumber(1.23456, 'fr'), '1,235');
    expect(formatNumber(1.23456, 'hi'), '1.235');
    expect(formatNumber(1.5, 'en-US'), '1.5');
  });

  // Each expected string is what ICU 78 writes for `Intl.NumberFormat` in
  // Node 26, CLDR 48's minimum grouping digits among it, in the symbols
  // `package:intl` 0.20.3 carries for the locale.
  test('a locale whose minimum grouping digits are 2 groups no number under '
      '10,000', () {
    expect(formatNumber(1234, 'es'), '1234');
    expect(formatNumber(12345, 'es'), '12.345');
    expect(formatNumber(1531, 'pl'), '1531');
    expect(formatNumber(15310, 'pl'), '15\u00a0310');
    expect(formatNumber(1531, 'pt-PT'), '1531');
    expect(formatNumber(15310, 'pt-PT'), '15\u00a0310');
    expect(formatNumber(9999, 'hu'), '9999');
  });

  test('a locale whose minimum grouping digits are 1 groups from 1,000', () {
    expect(formatNumber(1531, 'en-US'), '1,531');
    expect(formatNumber(1531, 'pt-BR'), '1.531');
    expect(formatNumber(1531, 'de'), '1.531');
    // Mexican Spanish is grouped as CLDR groups it, not as Spanish is.
    expect(formatNumber(1234, 'es-MX'), '1,234');
  });

  test('the grouping reads the number as rounded, its sign set aside', () {
    expect(formatNumber(9999.96, 'es', maximumFractionDigits: 1), '10.000');
    expect(formatNumber(9999.94, 'es', maximumFractionDigits: 1), '9999,9');
    expect(formatNumber(-1234, 'es'), '-1234');
    expect(formatNumber(-12345, 'es'), '-12.345');
  });

  // CLDR 48's minimum grouping digits are read by language and region, as
  // `sdk-kotlin` reads them, where `package:intl` holds a region's symbols or
  // not: Latin American Spanish groups from 1,000, and the Portuguese of
  // Portugal and the locales that follow it, and Ukraine's Russian, from
  // 10,000, each in the symbols of the locale `package:intl` reads it as.
  test('a locale is grouped from its region\'s own minimum grouping digits, '
      'whatever locale the data writes it in', () {
    expect(formatNumber(1234, 'es-AR'), '1.234');
    expect(formatNumber(1234, 'es-CL'), '1.234');
    expect(formatNumber(1234, 'es-419'), '1,234');
    expect(formatNumber(1234, 'es-ES'), '1234');
    for (final locale in ['pt-MZ', 'pt-CV', 'pt-CH', 'pt-LU', 'ru-UA']) {
      expect(formatNumber(1234, locale), '1234', reason: locale);
    }
    expect(formatNumber(1234, 'ru'), '1\u00a0234');
    expect(formatNumber(1234, 'pt-BR'), '1.234');
  });

  test('a tag the locale data holds nothing for is written as the locale it '
      'reads as', () {
    expect(formatNumber(1234, 'tlh'), '1,234');
    expect(formatNumber(12345, 'es-AR'), '12.345');
  });
}
