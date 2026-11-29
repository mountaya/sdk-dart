import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/date_symbols.dart' show DateSymbols;
import 'package:intl/intl.dart';

import '../contracts/date_length.dart';
import '../contracts/time_length.dart';
import '../engines/formatter_cache.dart';
import 'french_date_pattern.dart';
import 'language_tag.dart';
import 'primary_language.dart';

/// Whether the date symbols `package:intl` carries have been installed.
bool _dateSymbolsInstalled = false;

/// Installs every locale's date symbols and patterns `package:intl` carries,
/// once, so a consumer never calls `initializeDateFormatting`.
///
/// `initializeDateFormatting` from the local data installs synchronously and
/// answers a future that is already complete; data a host installed first is
/// kept.
void _installDateSymbols() {
  if (_dateSymbolsInstalled) return;
  _dateSymbolsInstalled = true;
  unawaited(initializeDateFormatting());
}

/// What [instant] reads in UTC, written by `package:intl` for [languageTag]:
/// its calendar date at [dateLength], its time of day at [timeLength], or both,
/// each the locale's own style of that length, its fields, order, words, digits
/// and hour cycle, in the Gregorian calendar, which is the only one
/// `package:intl` carries.
///
/// Neither length named writes the long date.
///
/// A caller writes the date and the time of another zone by handing that
/// zone's wall time as a UTC `DateTime`. Each style is the locale's pattern as
/// CLDR states it, never a skeleton matched against the locale's formats, so
/// `DateLength.short` is `3/14/26` in American English. A date with a time is
/// the locale's join for a date of that length, never the join of the time's
/// length nor a separator of Geo's: French joins a short date and a time with
/// a space, and a medium one with a comma. The locale is always the one named,
/// never `Intl.defaultLocale`; a tag `package:intl` holds no data for reads as
/// its language, then as English.
///
/// A date in French, whatever the tag's region, is set in French typography
/// (`frenchDatePattern`): the first of a month beside its month is `1er` and
/// every space a no-break one, `1er janv. 2027` at `DateLength.medium`.
/// This is the one home of every date Geo writes for a reader, and a French
/// pattern is cached once for the first of a month and once for every other
/// day, so a write builds nothing.
String localeDateText(
  DateTime instant,
  String languageTag, {
  DateLength? dateLength,
  TimeLength? timeLength,
}) {
  _installDateSymbols();
  final date = timeLength == null ? dateLength ?? DateLength.long : dateLength;
  final wallTime = instant.toUtc();
  final french = _writesFrench(languageTag);
  final first = french && wallTime.day == 1;
  final format = FormatterCache.shared.read<DateFormat>(
    'dateTime|$languageTag|${date?.name}|${timeLength?.name}|${_variant(french, first)}',
    () {
      final locale = _verified(languageTag);
      final pattern = localePattern(
        DateFormat(null, locale).dateSymbols,
        date,
        timeLength,
      );
      return DateFormat(
        french ? frenchDatePattern(pattern, firstOfMonth: first) : pattern,
        locale,
      );
    },
  );
  return format.format(wallTime);
}

/// Whether [languageTag] writes French, whatever its region.
bool _writesFrench(String languageTag) => primaryLanguage(languageTag) == 'fr';

/// The part of a cached formatter's key that tells a French pattern for the
/// first of a month from the one for every other day, and both from a pattern
/// in any other language.
String _variant(bool french, bool first) => switch ((french, first)) {
  (false, _) => 'plain',
  (true, false) => 'french',
  (true, true) => 'french-first',
};

/// The locale `package:intl` holds data for that [languageTag] reads as: the
/// tag, then its language, then English.
String _verified(String languageTag) =>
    Intl.verifiedLocale(
      languageTag,
      DateFormat.localeExists,
      onFailure: (_) => fallbackLanguage,
    ) ??
    fallbackLanguage;

/// The pattern [symbols] state for a date at [date], a time of day at [time],
/// or both: the date's style, the time's, or the locale's join for a date of
/// that length, `DATETIMEFORMATS` at the date's place, with the date's pattern
/// for its `{1}` and the time's for its `{0}`.
///
/// Each pattern is put in once, as it stands, so a word the join quotes, `at`
/// in `{1} 'at' {0}`, and a placeholder's text inside a pattern are left as
/// they are. A time is the short or the medium style alone, the styles that
/// name no zone. Where neither length is named, the pattern is the long
/// date's. Package-scoped: the tests hold every locale's patterns to it.
String localePattern(DateSymbols symbols, DateLength? date, TimeLength? time) {
  final datePattern = symbols.DATEFORMATS[_dateIndex(date ?? DateLength.long)];
  if (time == null) return datePattern;
  final timePattern = symbols.TIMEFORMATS[_timeIndex(time)];
  if (date == null) return timePattern;
  return symbols.DATETIMEFORMATS[_dateIndex(date)].replaceAllMapped(
    _placeholder,
    (found) => found[1] == '1' ? datePattern : timePattern,
  );
}

/// A placeholder of a locale's join: `{1}` for the date, `{0}` for the time.
final RegExp _placeholder = RegExp(r'\{([01])\}');

/// The moment [wallTime] reads, its own fields as they stand, written by
/// `package:intl` for a reader of [locale]: the weekday, the day and the month
/// abbreviated where the language abbreviates them, then the hour and the
/// minute in the hour cycle the locale keeps, `Sat, Mar 14 9:26 AM` in
/// American English and `sam. 14 mars 09:26` in French, set in French
/// typography as [localeDateText] sets a French date, so the first of a month
/// is `sam. 1er mars 09:26` with every space a no-break one.
///
/// It is what a time slider's thumb reads its instant as, in the device's
/// time zone, which the caller places the instant in first, since a rule of
/// Geo reads no zone of the device's. A locale that is no language tag reads
/// as English, and a tag `package:intl` holds no data for reads as its
/// language, then as English. Package-scoped: the elements' layers panel
/// reads it, and neither native SDK publishes the moment its panel writes
/// through its platform's locale services.
String localeMomentText(DateTime wallTime, String locale) {
  _installDateSymbols();
  final tag = languageTag(locale);
  final french = _writesFrench(tag);
  final first = french && wallTime.day == 1;
  final format = FormatterCache.shared.read<DateFormat>(
    'moment|$tag|${_variant(french, first)}',
    () {
      final verified = _verified(tag);
      final moment = DateFormat.MMMEd(verified).add_jm();
      return switch (moment.pattern) {
        final String pattern when french => DateFormat(
          frenchDatePattern(pattern, firstOfMonth: first),
          verified,
        ),
        _ => moment,
      };
    },
  );
  return format.format(wallTime);
}

/// Where the pattern of [length] stands among a locale's date styles, and its
/// join among the locale's joins, which CLDR lists full, long, medium and
/// short, in that order.
int _dateIndex(DateLength length) => switch (length) {
  DateLength.full => 0,
  DateLength.long => 1,
  DateLength.medium => 2,
  DateLength.short => 3,
};

/// Where the pattern of [length] stands among a locale's time styles, which
/// CLDR lists full, long, medium and short, in that order: the full and the
/// long name the zone, and no length reaches them.
int _timeIndex(TimeLength length) => switch (length) {
  TimeLength.medium => 2,
  TimeLength.short => 3,
};
