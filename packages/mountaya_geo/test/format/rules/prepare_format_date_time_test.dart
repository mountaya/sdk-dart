import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

/// A zone a host might install, three hours east of Greenwich.
final tz.Location _plusThree = tz.Location(
  'Host/Plus_Three',
  const [tz.minTime],
  const [0],
  const [tz.TimeZone(Duration(hours: 3), isDst: false, abbreviation: '+03')],
);

void main() {
  // Each test starts with no zone data installed, as an app does.
  setUp(tz.timeZoneDatabase.clear);
  tearDown(tz.timeZoneDatabase.clear);

  test('installs the full data set, decoded on another isolate, which '
      'formatDateTime reads', () async {
    expect(tz.timeZoneDatabase.isInitialized, isFalse);

    await prepareFormatDateTime();

    expect(tz.timeZoneDatabase.locations, hasLength(greaterThan(500)));
    expect(tz.timeZoneDatabase.locations, contains('Asia/Calcutta'));
    expect(identical(tz.local, tz.UTC), isTrue);
    final paris = tz.timeZoneDatabase.locations['Europe/Paris'];
    expect(
      formatDateTime(
        DateTime.utc(2026, 3, 29, 22, 30),
        'en-US',
        'Europe/Paris',
      ),
      'March 30, 2026',
    );
    expect(
      identical(tz.timeZoneDatabase.locations['Europe/Paris'], paris),
      isTrue,
      reason: 'formatDateTime read the zones the warm-up installed',
    );
  });

  test('keeps a data set the host installed first, and decodes '
      'nothing', () async {
    tz.timeZoneDatabase.add(_plusThree);

    await prepareFormatDateTime();

    expect(tz.timeZoneDatabase.locations.keys, ['Host/Plus_Three']);
  });

  test('keeps a data set installed while it decodes, and drops its '
      'own', () async {
    final preparing = prepareFormatDateTime();
    tz.timeZoneDatabase.add(_plusThree);

    await preparing;

    expect(tz.timeZoneDatabase.locations.keys, ['Host/Plus_Three']);
  });

  test('a formatDateTime that runs first decodes on its own, and the warm-up '
      'replaces nothing', () async {
    final preparing = prepareFormatDateTime();
    expect(
      formatDateTime(
        DateTime.utc(2026, 3, 14, 18, 30),
        'en-US',
        'Asia/Kolkata',
      ),
      'March 15, 2026',
    );
    final kolkata = tz.timeZoneDatabase.locations['Asia/Kolkata'];
    expect(kolkata, isNotNull);

    await preparing;

    expect(
      identical(tz.timeZoneDatabase.locations['Asia/Kolkata'], kolkata),
      isTrue,
    );
  });

  test('a call made while one decodes answers the same future, and one made '
      'after decodes afresh only where the set was cleared', () async {
    final first = prepareFormatDateTime();
    final second = prepareFormatDateTime();
    expect(identical(first, second), isTrue);
    await first;
    final paris = tz.timeZoneDatabase.locations['Europe/Paris'];

    await prepareFormatDateTime();
    expect(
      identical(tz.timeZoneDatabase.locations['Europe/Paris'], paris),
      isTrue,
      reason: 'a set installed is kept',
    );

    tz.timeZoneDatabase.clear();
    await prepareFormatDateTime();
    expect(tz.timeZoneDatabase.locations, contains('Europe/Paris'));
  });
}
