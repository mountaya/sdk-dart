import 'package:mountaya_client/src/retry/rules/parse_retry_after.dart';
import 'package:test/test.dart';

/// The edges of `transport.errors.retry-after` no fixture case reaches, as `CONTRACT-GAPS.md` in
/// `sdk-swift` answers them: the three formats RFC 9110 has a recipient accept, each spelled
/// exactly, a two-digit year no more than fifty years ahead, a second of 60 read as the next minute,
/// the spaces and tabs around the value trimmed, and a count past 64 bits ignored.
void main() {
  // A Friday.
  final now = DateTime.utc(2027, 1, 15, 8);

  test('reads the preferred format and the two obsolete ones', () {
    const minute = Duration(minutes: 1);
    expect(parseRetryAfter('Fri, 15 Jan 2027 08:01:00 GMT', now), minute);
    expect(parseRetryAfter('Friday, 15-Jan-27 08:01:00 GMT', now), minute);
    expect(parseRetryAfter('Fri Jan 15 08:01:00 2027', now), minute);
    expect(
      parseRetryAfter('Fri Feb  5 08:00:00 2027', now),
      const Duration(days: 21),
    );
  });

  test(
    'spells each format exactly, its names in their case and every field its width',
    () {
      for (final header in [
        'fri, 15 Jan 2027 08:01:00 GMT',
        'Fri, 15 jan 2027 08:01:00 GMT',
        'Fri, 15 Jan 2027 08:01:00 gmt',
        'Fri, 15 Jan 2027 08:01:00 UTC',
        'Fri, 5 Jan 2027 08:01:00 GMT',
        'Fri,  15 Jan 2027 08:01:00 GMT',
        'Fri, 15 Jan 27 08:01:00 GMT',
        'Fri, 15 Jan 2027 8:01:00 GMT',
        'Fri 15 Jan 2027 08:01:00 GMT',
        'Friday, 15-Jan-2027 08:01:00 GMT',
        'Fri, 15-Jan-27 08:01:00 GMT',
        'Fri Jan 5 08:01:00 2027',
        'Fri Jan 15 08:01:00 2027 GMT',
      ]) {
        expect(parseRetryAfter(header, now), isNull, reason: header);
      }
    },
  );

  test('reads a two-digit year as the one no more than fifty years ahead', () {
    expect(
      parseRetryAfter('Friday, 15-Jan-77 08:00:00 GMT', now),
      DateTime.utc(2077, 1, 15, 8).difference(now),
    );
    // 2078 lies more than fifty years ahead, so the year is 1978, long past.
    expect(
      parseRetryAfter('Sunday, 15-Jan-78 08:00:00 GMT', now),
      Duration.zero,
    );
  });

  test('rounds a date\'s distance up to whole seconds', () {
    final date = DateTime.utc(2027, 1, 15, 8, 1);
    const header = 'Fri, 15 Jan 2027 08:01:00 GMT';
    expect(
      parseRetryAfter(
        header,
        date.subtract(const Duration(seconds: 59, milliseconds: 400)),
      ),
      const Duration(minutes: 1),
    );
    expect(
      parseRetryAfter(header, date.subtract(const Duration(milliseconds: 400))),
      const Duration(seconds: 1),
    );
    expect(
      parseRetryAfter(header, date.subtract(const Duration(microseconds: 1))),
      const Duration(seconds: 1),
    );
    expect(
      parseRetryAfter(header, date.subtract(const Duration(seconds: 59))),
      const Duration(seconds: 59),
    );
  });

  test('reads a second of 60 as the next minute, and refuses one past it', () {
    expect(
      parseRetryAfter('Fri, 15 Jan 2027 08:00:60 GMT', now),
      const Duration(minutes: 1),
    );
    expect(parseRetryAfter('Fri, 15 Jan 2027 08:00:61 GMT', now), isNull);
  });

  test(
    'trims the spaces and tabs around a value, and no other white space',
    () {
      expect(parseRetryAfter(' \t30\t ', now), const Duration(seconds: 30));
      expect(
        parseRetryAfter('\tFri, 15 Jan 2027 08:01:00 GMT ', now),
        const Duration(minutes: 1),
      );
      expect(parseRetryAfter('\u00a030', now), isNull);
      expect(parseRetryAfter('\n30', now), isNull);
      expect(parseRetryAfter('30\r', now), isNull);
    },
  );

  test('ignores a count past 64 bits, as neither spelling', () {
    expect(parseRetryAfter('9223372036854775808', now), isNull);
    expect(parseRetryAfter('99999999999999999999', now), isNull);
  });

  // A `Duration` holds its microseconds in 64 bits, so a count of seconds within 64 bits may be
  // longer than one holds: it is the longest wait, which no budget fits, never a wrapped one.
  test('reads a count longer than a Duration holds as the longest wait', () {
    const longest = Duration(seconds: 9223372036854);
    expect(parseRetryAfter('9223372036854', now), longest);
    expect(parseRetryAfter('9223372036855', now), longest);
    expect(parseRetryAfter('10000000000000', now), longest);
    expect(parseRetryAfter('9223372036854775807', now), longest);
  });
}
