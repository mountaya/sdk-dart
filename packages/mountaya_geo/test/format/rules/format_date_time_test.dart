import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

/// Every name under which the tz database keeps Coordinated Universal Time.
const List<String> _universalNames = [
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
];

/// The American English long date [instant] falls on in [zone], or `none`.
String _date(DateTime instant, String zone) =>
    formatDateTime(instant, 'en-US', zone) ?? 'none';

/// The German short time of day [instant] reads in [zone], or `none`: the
/// hour and the minute on a 24-hour clock.
String _time(DateTime instant, String zone) =>
    formatDateTime(instant, 'de-DE', zone, timeLength: TimeLength.short) ??
    'none';

void main() {
  final instant = DateTime.utc(2026, 3, 14, 23, 30);

  // Run first, while no zone data is installed: UTC's names install none.
  test('every name of Coordinated Universal Time is read alike, without the '
      'zone data', () {
    for (final name in _universalNames) {
      expect(_date(instant, name), 'March 14, 2026', reason: name);
      expect(_time(instant, name), '23:30', reason: name);
    }
    expect(tz.timeZoneDatabase.isInitialized, isFalse);
  });

  test('an instant is placed at the offset its zone keeps then, across a '
      'change of offset', () {
    // Paris moves from UTC+1 to UTC+2 at 01:00 UTC on 29 March 2026, and back
    // at 01:00 UTC on 25 October 2026.
    expect(
      _date(DateTime.utc(2026, 3, 28, 22, 30), 'Europe/Paris'),
      'March 28, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 28, 23, 30), 'Europe/Paris'),
      'March 29, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 29, 21, 30), 'Europe/Paris'),
      'March 29, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 29, 22, 30), 'Europe/Paris'),
      'March 30, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 10, 24, 22, 30), 'Europe/Paris'),
      'October 25, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 10, 25, 22, 30), 'Europe/Paris'),
      'October 25, 2026',
    );
    expect(tz.timeZoneDatabase.isInitialized, isTrue);
  });

  test('a time of day is the wall clock of its zone, which skips the hour '
      'its clocks go forward and repeats the one they go back', () {
    // 01:59 and 03:00 in Paris are one minute apart on 29 March 2026.
    expect(_time(DateTime.utc(2026, 3, 29, 0, 59), 'Europe/Paris'), '01:59');
    expect(_time(DateTime.utc(2026, 3, 29, 1), 'Europe/Paris'), '03:00');
    // And 02:30 is read twice on 25 October 2026, an hour apart.
    expect(_time(DateTime.utc(2026, 10, 25, 0, 30), 'Europe/Paris'), '02:30');
    expect(_time(DateTime.utc(2026, 10, 25, 1, 30), 'Europe/Paris'), '02:30');
  });

  test('a zone half an hour off the hour places the instant at its offset', () {
    // Kolkata keeps UTC+05:30.
    expect(
      _date(DateTime.utc(2026, 3, 14, 18, 29), 'Asia/Kolkata'),
      'March 14, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 14, 18, 30), 'Asia/Kolkata'),
      'March 15, 2026',
    );
    expect(_time(DateTime.utc(2026, 3, 14, 18, 30), 'Asia/Kolkata'), '00:00');
  });

  test('a zone three quarters of an hour off the hour places the instant at '
      'its offset', () {
    // Kathmandu keeps UTC+05:45.
    expect(
      _date(DateTime.utc(2026, 3, 14, 18, 14), 'Asia/Kathmandu'),
      'March 14, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 14, 18, 15), 'Asia/Kathmandu'),
      'March 15, 2026',
    );
    expect(_time(DateTime.utc(2026, 3, 14), 'Asia/Kathmandu'), '05:45');
  });

  test('a zone west of Greenwich places the instant on the day before', () {
    // Los Angeles keeps UTC-07:00 from 8 March 2026.
    expect(
      _date(DateTime.utc(2026, 3, 15, 6, 59), 'America/Los_Angeles'),
      'March 14, 2026',
    );
    expect(
      _date(DateTime.utc(2026, 3, 15, 7), 'America/Los_Angeles'),
      'March 15, 2026',
    );
    expect(
      _time(DateTime.utc(2026, 3, 15, 6, 59), 'America/Los_Angeles'),
      '23:59',
    );
  });

  test('the instant is read whatever zone its DateTime holds it in', () {
    final kolkataMidnight = DateTime.utc(2026, 3, 14, 18, 30).toLocal();
    expect(_date(kolkataMidnight, 'Asia/Kolkata'), 'March 15, 2026');
    expect(_date(kolkataMidnight, 'UTC'), 'March 14, 2026');
    expect(_time(kolkataMidnight, 'Asia/Kolkata'), '00:00');
    expect(_time(kolkataMidnight, 'UTC'), '18:30');
  });

  test('the date in a zone is written at the length and in the language '
      'asked', () {
    expect(
      formatDateTime(
        instant,
        'fr-FR',
        'Europe/Paris',
        dateLength: DateLength.full,
      ),
      'dimanche 15 mars 2026',
    );
    expect(
      formatDateTime(
        instant,
        'de-DE',
        'Europe/Paris',
        dateLength: DateLength.short,
      ),
      '15.03.26',
    );
  });

  test('a time of day is written at the length asked, on the clock its '
      'locale keeps', () {
    // 00:00 UTC on 14 March 2026 is 13:00 in Auckland, on daylight time.
    final noonPast = DateTime.utc(2026, 3, 14);
    String time(String locale, TimeLength length) =>
        formatDateTime(
          noonPast,
          locale,
          'Pacific/Auckland',
          timeLength: length,
        ) ??
        'none';
    expect(time('de-DE', TimeLength.short), '13:00');
    expect(time('de-DE', TimeLength.medium), '13:00:00');
    expect(time('ko-KR', TimeLength.short), '오후 1:00');
    expect(time('ko-KR', TimeLength.medium), '오후 1:00:00');
    expect(time('en-US', TimeLength.short), '1:00 PM');
    expect(time('en-US', TimeLength.medium), '1:00:00 PM');
  });

  test('the second a medium time writes is the one the instant has begun, '
      'never rounded up', () {
    expect(
      formatDateTime(
        DateTime.utc(2026, 3, 14, 9, 26, 53, 999),
        'de-DE',
        'UTC',
        timeLength: TimeLength.medium,
      ),
      '09:26:53',
    );
  });

  test('a date with a time is the date and the time its zone reads, joined as '
      'the locale joins a date of that length', () {
    // 00:00 UTC on 14 March 2026 is 20:00 on the 13th in New York.
    final evening = DateTime.utc(2026, 3, 14);
    expect(
      formatDateTime(
        evening,
        'de-DE',
        'America/New_York',
        dateLength: DateLength.medium,
        timeLength: TimeLength.short,
      ),
      '13.03.2026, 20:00',
    );
    // French joins a short date with a space, and a medium one with a comma,
    // whatever the time's length, each space a no-break one, as every space
    // inside a French date is.
    expect(
      formatDateTime(
        evening,
        'fr-FR',
        'Asia/Kathmandu',
        dateLength: DateLength.short,
        timeLength: TimeLength.medium,
      ),
      '14/03/2026 05:45:00',
    );
    expect(
      formatDateTime(
        evening,
        'fr-FR',
        'Asia/Kathmandu',
        dateLength: DateLength.medium,
        timeLength: TimeLength.medium,
      ),
      '14 mars 2026, 05:45:00',
    );
  });

  test('neither length named writes the long date', () {
    expect(
      formatDateTime(instant, 'fr-FR', 'Europe/Paris'),
      formatDateTime(
        instant,
        'fr-FR',
        'Europe/Paris',
        dateLength: DateLength.long,
      ),
    );
    expect(formatDateTime(instant, 'fr-FR', 'Europe/Paris'), '15 mars 2026');
  });

  test('a link the tz database keeps for an older name answers what its '
      'zone answers', () {
    for (final (link, zone, at) in [
      ('Asia/Calcutta', 'Asia/Kolkata', DateTime.utc(2026, 3, 14, 18, 30)),
      ('Asia/Katmandu', 'Asia/Kathmandu', DateTime.utc(2026, 3, 14, 18, 15)),
      ('US/Eastern', 'America/New_York', DateTime.utc(2026, 3, 15, 3, 30)),
      ('Europe/Kiev', 'Europe/Kyiv', DateTime.utc(2026, 7, 1, 21, 30)),
    ]) {
      expect(_date(at, link), _date(at, zone), reason: link);
      expect(_date(at, link), isNot('none'), reason: link);
      expect(_time(at, link), _time(at, zone), reason: link);
    }
    // 03:30 UTC on 15 March 2026 is 23:30 on the 14th in New York, on
    // daylight time since the 8th.
    expect(
      _date(DateTime.utc(2026, 3, 15, 3, 30), 'US/Eastern'),
      'March 14, 2026',
    );
    expect(_time(DateTime.utc(2026, 3, 15, 3, 30), 'US/Eastern'), '23:30');
  });

  test('an instant in any year of the zone data is placed at the offset its '
      'zone kept then', () {
    // Paris keeps UTC+2 in summer: 22:30 UTC is 00:30 the next day.
    expect(
      _date(DateTime.utc(2019, 7, 1, 22, 30), 'Europe/Paris'),
      'July 2, 2019',
    );
    expect(
      _date(DateTime.utc(2035, 7, 1, 22, 30), 'Europe/Paris'),
      'July 2, 2035',
    );
    // And UTC+1 in winter: 22:30 UTC is 23:30 the same day.
    expect(
      _date(DateTime.utc(2035, 1, 15, 22, 30), 'Europe/Paris'),
      'January 15, 2035',
    );
    // France kept no summer time in 1975.
    expect(
      _date(DateTime.utc(1975, 7, 1, 22, 30), 'Europe/Paris'),
      'July 1, 1975',
    );
    expect(_time(DateTime.utc(1975, 7, 1, 22, 30), 'Europe/Paris'), '23:30');
  });

  test('a name the zone data holds no zone of answers null', () {
    expect(formatDateTime(instant, 'en-US', 'Mars/Olympus_Mons'), isNull);
    expect(
      formatDateTime(
        instant,
        'en-US',
        'Mars/Olympus_Mons',
        timeLength: TimeLength.short,
      ),
      isNull,
    );
    expect(
      formatDateTime(
        instant,
        'en-US',
        'Mars/Olympus_Mons',
        dateLength: DateLength.medium,
        timeLength: TimeLength.short,
      ),
      isNull,
    );
    expect(formatDateTime(instant, 'en-US', ''), isNull);
    // A name is matched exactly, letter case included.
    expect(formatDateTime(instant, 'en-US', 'europe/paris'), isNull);
  });

  test('a locale that is no language tag reads as English', () {
    expect(formatDateTime(instant, '', 'UTC'), 'March 14, 2026');
    expect(
      formatDateTime(instant, '', 'UTC', timeLength: TimeLength.short),
      '11:30 PM',
    );
  });

  test('an underscore parts subtags as a hyphen does', () {
    expect(formatDateTime(instant, 'fr_FR', 'UTC'), '14 mars 2026');
  });

  // `sdk/SPEC.md` §7 puts a tag's own hour cycle outside the contract, and
  // `package:intl` reads none: the locale's clock is written.
  test('an hour cycle a tag names of its own is not read', () {
    expect(
      formatDateTime(
        DateTime.utc(2026, 3, 14),
        'en-US-u-hc-h23',
        'Asia/Kathmandu',
        timeLength: TimeLength.short,
      ),
      '5:45 AM',
    );
  });

  // Run last, since it replaces the zone data the tests above read.
  test('a data set a host installed first is kept and read', () {
    final database = tz.timeZoneDatabase..clear();
    addTearDown(database.clear);
    database.add(
      tz.Location('Host/Plus_Three', const [tz.minTime], const [0], const [
        tz.TimeZone(Duration(hours: 3), isDst: false, abbreviation: '+03'),
      ]),
    );

    expect(
      _date(DateTime.utc(2026, 3, 14, 21), 'Host/Plus_Three'),
      'March 15, 2026',
    );
    expect(_time(DateTime.utc(2026, 3, 14, 21), 'Host/Plus_Three'), '00:00');
    expect(formatDateTime(instant, 'en-US', 'Europe/Paris'), isNull);
    expect(database.locations.keys, ['Host/Plus_Three']);
  });
}
