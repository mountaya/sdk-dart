import 'package:mountaya_client/src/dates/dates.dart';
import 'package:test/test.dart';

/// The anchor's edges no fixture case reaches, resolved as `CONTRACT-GAPS.md` in `sdk-swift`
/// records: upper-case `T` and `Z`, a colon in the offset, every field in range, `-00:00` read as
/// UTC, and nothing after the zone.
void main() {
  group('parseTimestamp', () {
    test('reads a timestamp in UTC', () {
      expect(
        parseTimestamp('2026-03-14T09:26:53Z'),
        DateTime.utc(2026, 3, 14, 9, 26, 53),
      );
    });

    test('applies an offset, to 23:59 either way', () {
      expect(
        parseTimestamp('2026-03-14T10:26:53+01:00'),
        DateTime.utc(2026, 3, 14, 9, 26, 53),
      );
      expect(
        parseTimestamp('2026-03-14T00:00:00+23:59'),
        DateTime.utc(2026, 3, 13, 0, 1),
      );
      expect(
        parseTimestamp('2026-03-14T00:00:00-23:59'),
        DateTime.utc(2026, 3, 14, 23, 59),
      );
    });

    test('reads -00:00 as UTC', () {
      expect(
        parseTimestamp('2026-03-14T09:26:53-00:00'),
        DateTime.utc(2026, 3, 14, 9, 26, 53),
      );
    });

    test(
      'keeps microseconds and drops the digits past them, never rounding',
      () {
        final instant = parseTimestamp('2026-03-14T09:26:53.123456789Z');
        expect(instant, DateTime.utc(2026, 3, 14, 9, 26, 53, 123, 456));
        expect(parseTimestamp('2026-12-31T23:59:59.9999999Z')?.year, 2026);
      },
    );

    test('answers an instant in UTC', () {
      expect(parseTimestamp('2026-03-14T10:26:53+01:00')?.isUtc, isTrue);
    });

    test('holds the day to its month, leap years included', () {
      expect(
        parseTimestamp('2028-02-29T12:00:00Z'),
        DateTime.utc(2028, 2, 29, 12),
      );
      expect(parseTimestamp('2026-02-29T12:00:00Z'), isNull);
      expect(parseTimestamp('2026-04-31T12:00:00Z'), isNull);
      expect(parseTimestamp('2026-04-00T12:00:00Z'), isNull);
    });

    for (final refused in [
      '2026-03-14t09:26:53Z',
      '2026-03-14T09:26:53z',
      '2026-03-14 09:26:53Z',
      '2026-03-14T09:26:53+0100',
      '2026-03-14T09:26:53+01',
      '2026-03-14T09:26:60Z',
      '2026-03-14T24:00:00Z',
      '2026-03-14T09:60:00Z',
      '2026-03-14T09:26:53+24:00',
      '2026-03-14T09:26:53Z ',
      ' 2026-03-14T09:26:53Z',
      '2026-03-14T09:26:53.Z',
      '2026-03-14T09:26Z',
      '2026-03-14',
      '+2026-03-14T09:26:53Z',
      '',
    ]) {
      test('refuses `$refused`', () => expect(parseTimestamp(refused), isNull));
    }
  });
}
