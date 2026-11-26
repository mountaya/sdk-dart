import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/dates/rules/format_timestamp.dart';
import 'package:test/test.dart';

void main() {
  group('formatTimestamp', () {
    test('writes UTC to the millisecond, three digits always', () {
      expect(
        formatTimestamp(DateTime.utc(2026, 3, 14, 9, 26, 53)),
        '2026-03-14T09:26:53.000Z',
      );
      expect(
        formatTimestamp(DateTime.utc(2026, 3, 14, 9, 26, 53, 7)),
        '2026-03-14T09:26:53.007Z',
      );
    });

    test('drops the microseconds, never rounding into the next second', () {
      expect(
        formatTimestamp(DateTime.utc(2026, 12, 31, 23, 59, 59, 999, 999)),
        '2026-12-31T23:59:59.999Z',
      );
    });

    test('writes a local instant in UTC', () {
      final local = DateTime.utc(2026, 3, 14, 9, 26, 53).toLocal();
      expect(formatTimestamp(local), '2026-03-14T09:26:53.000Z');
    });

    test('writes a year RFC 3339 cannot in ISO 8601\'s expanded form', () {
      expect(
        formatTimestamp(DateTime.utc(12026)),
        '+012026-01-01T00:00:00.000Z',
      );
      expect(formatTimestamp(DateTime.utc(-1)), '-000001-01-01T00:00:00.000Z');
      expect(formatTimestamp(DateTime.utc(7)), '0007-01-01T00:00:00.000Z');
    });

    test('reads back what it writes', () {
      final instant = DateTime.utc(2026, 3, 14, 9, 26, 53, 123);
      expect(parseTimestamp(formatTimestamp(instant)), instant);
    });
  });
}
