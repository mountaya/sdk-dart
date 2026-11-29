import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart';
import 'package:mountaya_geo/src/format/contracts/date_length.dart';
import 'package:mountaya_geo/src/format/contracts/time_length.dart';
import 'package:mountaya_geo/src/format/rules/locale_date_text.dart';
import 'package:test/test.dart';

/// [pattern] with its quoted text taken out, the letters `DateFormat` reads.
String _unquoted(String pattern) => pattern.replaceAll(RegExp("'[^']*'"), '');

void main() {
  // Saturday 14 March 2026.
  final instant = DateTime.utc(2026, 3, 14, 12);

  Map<DateLength, String> lengths(String languageTag) => {
    for (final length in DateLength.values)
      length: localeDateText(instant, languageTag, dateLength: length),
  };

  Map<TimeLength, String> times(String languageTag) => {
    for (final length in TimeLength.values)
      length: localeDateText(instant, languageTag, timeLength: length),
  };

  // Each expected string is the locale's date style as CLDR 48 states it,
  // `DateSymbols.DATEFORMATS` in `package:intl` 0.20.3, and is what ICU 78
  // writes for `Intl.DateTimeFormat`'s `dateStyle` of that length in Node
  // 26: the short style is the locale's own, never a skeleton's digits.
  test('each length is American English\'s own date style', () {
    expect(lengths('en-US'), {
      DateLength.short: '3/14/26',
      DateLength.medium: 'Mar 14, 2026',
      DateLength.long: 'March 14, 2026',
      DateLength.full: 'Saturday, March 14, 2026',
    });
  });

  test('each length is French\'s own date style', () {
    expect(lengths('fr'), {
      DateLength.short: '14/03/2026',
      DateLength.medium: '14 mars 2026',
      DateLength.long: '14 mars 2026',
      DateLength.full: 'samedi 14 mars 2026',
    });
  });

  test('each length is German\'s own date style', () {
    expect(lengths('de'), {
      DateLength.short: '14.03.26',
      DateLength.medium: '14.03.2026',
      DateLength.long: '14. März 2026',
      DateLength.full: 'Samstag, 14. März 2026',
    });
  });

  // Each expected string is the locale's time style as CLDR 48 states it,
  // `DateSymbols.TIMEFORMATS` in `package:intl` 0.20.3, on the locale's own
  // clock: English keeps 12 hours, its day period set apart by U+202F, German
  // 24, and Korean 12, its day period first.
  test('each time length is the locale\'s own time style, on its own '
      'clock', () {
    expect(times('en-US'), {
      TimeLength.short: '12:00 PM',
      TimeLength.medium: '12:00:00 PM',
    });
    expect(times('de'), {
      TimeLength.short: '12:00',
      TimeLength.medium: '12:00:00',
    });
    expect(times('ko'), {
      TimeLength.short: '오후 12:00',
      TimeLength.medium: '오후 12:00:00',
    });
  });

  test('a time carries the locale\'s digits', () {
    expect(
      localeDateText(instant, 'ne-NP', timeLength: TimeLength.short),
      '१२:००',
    );
  });

  test('a date with a time is joined as the locale joins a date of that '
      'length, whatever the time\'s', () {
    String both(String tag, DateLength date, TimeLength time) =>
        localeDateText(instant, tag, dateLength: date, timeLength: time);
    // French joins a short date with a space and every other with a comma,
    // each space a no-break one, as every space inside a French date is.
    expect(
      both('fr', DateLength.short, TimeLength.medium),
      '14/03/2026 12:00:00',
    );
    expect(both('fr', DateLength.short, TimeLength.short), '14/03/2026 12:00');
    expect(
      both('fr', DateLength.medium, TimeLength.medium),
      '14 mars 2026, 12:00:00',
    );
    expect(
      both('fr', DateLength.medium, TimeLength.short),
      '14 mars 2026, 12:00',
    );
    expect(
      both('en-US', DateLength.medium, TimeLength.short),
      'Mar 14, 2026, 12:00 PM',
    );
    expect(
      both('ko', DateLength.medium, TimeLength.short),
      '2026. 3. 14. 오후 12:00',
    );
  });

  group('French typography', () {
    // 09:26 on Friday 1 January 2027.
    final first = DateTime.utc(2027, 1, 1, 9, 26);

    test('writes the first of a month beside its month as `1er`, and every '
        'space as a no-break one', () {
      expect(
        {
          for (final length in DateLength.values)
            length: localeDateText(first, 'fr', dateLength: length),
        },
        {
          DateLength.short: '01/01/2027',
          DateLength.medium: '1er janv. 2027',
          DateLength.long: '1er janvier 2027',
          DateLength.full: 'vendredi 1er janvier 2027',
        },
      );
    });

    test('writes the first and every other day through formatters of their '
        'own', () {
      final second = DateTime.utc(2027, 1, 2);
      String long(DateTime at) =>
          localeDateText(at, 'fr', dateLength: DateLength.long);
      expect(long(first), '1er janvier 2027');
      expect(long(second), '2 janvier 2027');
      expect(long(first), '1er janvier 2027');
    });

    test('holds in every region French is written in', () {
      expect(
        localeDateText(first, 'fr-CA', dateLength: DateLength.medium),
        '1er janv. 2027',
      );
      expect(
        localeDateText(first, 'fr_CH', dateLength: DateLength.long),
        '1er janvier 2027',
      );
      // A time of day alone takes no ordinal, and its spaces are no-break.
      expect(
        localeDateText(first, 'fr-CA', timeLength: TimeLength.short),
        '09 h 26',
      );
    });

    test('leaves every other language as its locale data writes it', () {
      expect(
        localeDateText(first, 'en-US', dateLength: DateLength.medium),
        'Jan 1, 2027',
      );
      expect(
        localeDateText(first, 'en-GB', dateLength: DateLength.long),
        '1 January 2027',
      );
    });
  });

  test('neither length named is the long date', () {
    expect(localeDateText(instant, 'en-US'), 'March 14, 2026');
    expect(localeDateText(instant, 'fr'), '14 mars 2026');
  });

  // `geo.format.locale-services` writes every date in the Gregorian calendar,
  // whatever the locale keeps or its tag names, the one `package:intl`
  // carries; its cases state Thai, and these hold Persian and Arabic too.
  test('a locale whose own calendar is another, and a tag that names '
      'another, are written in the Gregorian calendar', () {
    const thai = '14 มีนาคม ค.ศ. 2026';
    expect(localeDateText(instant, 'th-TH', dateLength: DateLength.long), thai);
    expect(
      localeDateText(
        instant,
        'th-TH-u-ca-buddhist',
        dateLength: DateLength.long,
      ),
      thai,
    );
    expect(
      localeDateText(
        instant,
        'th-TH-u-ca-buddhist',
        dateLength: DateLength.medium,
        timeLength: TimeLength.medium,
      ),
      '14 มี.ค. 2026 12:00:00',
    );
    const persian = '۱۴ مارس ۲۰۲۶';
    expect(
      localeDateText(instant, 'fa-IR', dateLength: DateLength.long),
      persian,
    );
    expect(
      localeDateText(
        instant,
        'fa-IR-u-ca-persian',
        dateLength: DateLength.long,
      ),
      persian,
    );
    expect(
      localeDateText(
        instant,
        'ar-SA-u-ca-islamic',
        dateLength: DateLength.long,
      ),
      '14 مارس 2026',
    );
  });

  test('a tag the locale data holds nothing for reads as its language', () {
    expect(
      localeDateText(instant, 'de-LU', dateLength: DateLength.short),
      '14.03.26',
    );
    expect(
      localeDateText(instant, 'tlh', dateLength: DateLength.short),
      '3/14/26',
    );
    expect(
      localeDateText(instant, 'de-LU', timeLength: TimeLength.short),
      '12:00',
    );
  });

  group('localePattern', () {
    // Every pattern a length names, alone or joined, in every locale
    // `package:intl` carries.
    final symbolsOf = dateTimeSymbolMap();
    final skeletons = dateTimePatternMap();
    DateSymbols symbolsNamed(String locale) =>
        symbolsOf[locale] ?? fail('`package:intl` carries no `$locale`');
    final named = [
      for (final date in [null, ...DateLength.values])
        for (final time in [null, ...TimeLength.values]) (date, time),
    ];

    test('the long date where neither length is named', () {
      for (final MapEntry(key: locale, value: symbols) in symbolsOf.entries) {
        expect(
          localePattern(symbols, null, null),
          localePattern(symbols, DateLength.long, null),
          reason: locale,
        );
      }
    });

    test('every locale states four date styles, four time styles and four '
        'joins, each join placing the date and the time once', () {
      for (final MapEntry(key: locale, value: symbols) in symbolsOf.entries) {
        expect(symbols.DATEFORMATS, hasLength(DateLength.values.length));
        expect(symbols.TIMEFORMATS, hasLength(4), reason: locale);
        expect(symbols.DATETIMEFORMATS, hasLength(4), reason: locale);
        for (final join in symbols.DATETIMEFORMATS) {
          expect('{1}'.allMatches(join), hasLength(1), reason: '$locale $join');
          expect('{0}'.allMatches(join), hasLength(1), reason: '$locale $join');
        }
      }
    });

    test('a date with a time is the join of the date\'s length, never the '
        'time\'s', () {
      final french = symbolsNamed('fr');
      expect(
        localePattern(french, DateLength.short, TimeLength.medium),
        'dd/MM/y HH:mm:ss',
      );
      expect(
        localePattern(french, DateLength.medium, TimeLength.short),
        'd MMM y, HH:mm',
      );
    });

    test('a word a join quotes stays a word', () {
      // `package:intl`'s ISO English joins a long date and a time with `at`,
      // which its pattern quotes.
      final iso = symbolsNamed('en_ISO');
      expect(
        localePattern(iso, DateLength.long, TimeLength.short),
        "y MMMM d 'at' HH:mm",
      );
      expect(
        localeDateText(
          instant,
          'en-ISO',
          dateLength: DateLength.long,
          timeLength: TimeLength.short,
        ),
        '2026 March 14 at 12:00',
      );
    });

    test('no time a length names holds a zone, which `package:intl` writes '
        'as nothing', () {
      for (final MapEntry(key: locale, value: symbols) in symbolsOf.entries) {
        for (final (date, time) in named) {
          final letters = _unquoted(localePattern(symbols, date, time));
          expect(letters, isNot(contains('z')), reason: '$locale $date $time');
          expect(letters, isNot(contains('v')), reason: '$locale $date $time');
        }
      }
    });

    test('no locale\'s pattern is a skeleton\'s name, which `DateFormat` would '
        'read as one', () {
      for (final MapEntry(key: locale, value: symbols) in symbolsOf.entries) {
        final names = skeletons[locale] ?? const <String, String>{};
        for (final (date, time) in named) {
          final pattern = localePattern(symbols, date, time);
          expect(
            names.containsKey(pattern),
            isFalse,
            reason: '$locale $date $time $pattern',
          );
        }
      }
    });
  });

  group('localeMomentText', () {
    // 09:26:53 on Saturday 14 March 2026, read as the wall time it states.
    final moment = DateTime.utc(2026, 3, 14, 9, 26, 53);

    test('writes the weekday, the day, the month, the hour and the minute in '
        'the locale\'s own order, words and hour cycle', () {
      expect(localeMomentText(moment, 'en-US'), 'Sat, Mar 14 9:26 AM');
      expect(localeMomentText(moment, 'fr'), 'sam. 14 mars 09:26');
      expect(localeMomentText(moment, 'de'), 'Sa., 14. März 09:26');
    });

    test('reads a locale spelt with an underscore as its tag, one with no '
        'data as its language, and one that is no tag as English', () {
      expect(localeMomentText(moment, 'fr_CH'), 'sam. 14 mars 09:26');
      expect(localeMomentText(moment, 'de-LU'), 'Sa., 14. März 09:26');
      expect(localeMomentText(moment, ''), 'Sat, Mar 14 9:26 AM');
      expect(localeMomentText(moment, 'tlh'), 'Sat, Mar 14 9:26 AM');
    });

    test('sets a French moment in French typography, the first of a month '
        'as `1er`', () {
      final first = DateTime.utc(2027, 1, 1, 9, 26);
      expect(localeMomentText(first, 'fr'), 'ven. 1er janv. 09:26');
      expect(localeMomentText(first, 'en-US'), 'Fri, Jan 1 9:26\u202fAM');
    });

    test('writes the fields the time states, in no zone of its own', () {
      final local = DateTime(2026, 3, 14, 9, 26);
      expect(localeMomentText(local, 'fr'), 'sam. 14 mars 09:26');
    });
  });
}
