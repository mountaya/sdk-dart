import 'package:timezone/data/latest_all.dart' as every_zone;
import 'package:timezone/timezone.dart' as tz;

import '../contracts/date_length.dart';
import '../contracts/time_length.dart';
import 'language_tag.dart';
import 'locale_date_text.dart';

/// The names under which the tz database keeps Coordinated Universal Time.
const Set<String> _universalZones = {
  'UTC',
  'Etc/UTC',
  'Etc/UCT',
  'UCT',
  'Etc/Universal',
  'Universal',
  'Etc/Zulu',
  'Zulu',
  'GMT',
  'Etc/GMT',
  'Etc/GMT0',
  'Etc/GMT+0',
  'Etc/GMT-0',
  'GMT0',
  'GMT+0',
  'GMT-0',
  'Etc/Greenwich',
  'Greenwich',
};

/// [instant] as it reads in [timeZone], an IANA zone name, written for a
/// reader of [locale], a BCP 47 language tag, through `package:intl`
/// (`geo.format.locale-services`): its date at [dateLength], its time of day
/// at [timeLength], or both.
///
/// Each length is the locale's own style of that length, its fields, order,
/// words and digits: 2026-03-14 is `March 14, 2026` in American English and
/// `14 mars 2026` in French at `DateLength.long`, and 13:00 is `13:00` in
/// German and `오후 1:00` in Korean at `TimeLength.short`, on the locale's own
/// 12- or 24-hour clock whatever clock the device is set to. A date with a
/// time is joined as the locale joins a date of that length and a time,
/// `2026. 3. 14. 오후 1:00` in Korean at `DateLength.medium` and
/// `TimeLength.short`, never by a separator of Geo's. Neither length named
/// writes the long date. A time of day names no zone, and has no long or full
/// length, since those styles name the zone.
///
/// A date in French, whatever the tag's region, is set in French typography,
/// which `package:intl` leaves undone: the first of a month beside its month
/// is `1er`, `1er janvier 2027` at `DateLength.long` and `vendredi 1er janvier
/// 2027` at `DateLength.full`, never in a date that writes its day in two
/// digits, `01/01/2027`, and every space is a no-break one, so a date never
/// breaks across two lines. The first is the first of [timeZone]. Every other
/// language reads as `package:intl` writes it, `Jan 1, 2027` in American
/// English.
///
/// The zone and the locale are arguments, never ambient defaults. The instant
/// is placed in the zone at the offset the zone keeps at that instant, a change
/// of offset included, and the zone places the date and the time alike: 22:30
/// UTC on 29 March 2026 is the 30th at 00:30 in `Europe/Paris`. The calendar is
/// the Gregorian one whatever the locale, since `package:intl` carries no
/// other. An underscore in [locale] parts subtags as a hyphen does, a value
/// that is no language tag reads as English, and an hour cycle a tag names of
/// its own, `-u-hc-`, is not read.
///
/// The zones are the tz database's as `package:timezone` carries it, its full
/// data set, which Geo installs on first use where no data set of that package
/// is installed, so a consumer never calls `initializeTimeZones`; a data set a
/// host installed first is kept, and read. The full set holds every zone and
/// every link the tz database keeps for an older name, so `Asia/Calcutta`
/// answers what `Asia/Kolkata` answers, with each zone's offsets from its
/// history through 2037, the last year the tz data 2026e `package:timezone`
/// 0.11 carries is compiled to: an instant after it takes the offset 2037
/// ends on. The names of Coordinated Universal Time are read without it. A
/// name is matched exactly, letter case included. Decoding the set costs some
/// 4 ms on a desktop computer and several frames' worth on a phone, on the
/// isolate that calls this first, so an app with a UI calls
/// `prepareFormatDateTime` once its first frame is drawn, which decodes it on
/// another isolate; a call made before that decode ends decodes on its own.
///
/// `null` where the data set holds no zone of that name, as a platform's
/// locale services answer for a zone they lack.
String? formatDateTime(
  DateTime instant,
  String locale,
  String timeZone, {
  DateLength? dateLength,
  TimeLength? timeLength,
}) {
  final tag = languageTag(locale);
  if (_universalZones.contains(timeZone)) {
    return localeDateText(
      instant,
      tag,
      dateLength: dateLength,
      timeLength: timeLength,
    );
  }
  final zone = _zoneNamed(timeZone);
  if (zone == null) return null;
  final offset = zone.timeZone(instant.millisecondsSinceEpoch).offset;
  return localeDateText(
    instant.toUtc().add(offset),
    tag,
    dateLength: dateLength,
    timeLength: timeLength,
  );
}

/// The zone the tz database names [name], a link included, from the data set
/// `package:timezone` holds, its full set installed first where none is;
/// `null` where the set holds no zone of that name.
tz.Location? _zoneNamed(String name) {
  final database = tz.timeZoneDatabase;
  if (!database.isInitialized) every_zone.initializeTimeZones();
  return database.locations[name];
}
