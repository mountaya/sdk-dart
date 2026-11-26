import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/ratelimit/rules/read_rate_limit.dart';
import 'package:test/test.dart';

/// The edges of `transport.ratelimit.parse` no case reaches, as `CONTRACT-GAPS.md` answers them: a
/// policy named twice, a figure that is no whole number of zero or more, and the integer's width.
void main() {
  test(
    'a policy named twice is kept twice, each reading the first figure of its name',
    () {
      expect(
        readRateLimit(
          '"minute";q=60;w=60, "minute";q=100',
          '"minute";r=12;t=30, "minute";r=1;t=5',
        ),
        const RateLimitState([
          RateLimitPolicy(
            name: 'minute',
            quota: 60,
            window: Duration(seconds: 60),
            remaining: 12,
            reset: Duration(seconds: 30),
          ),
          RateLimitPolicy(
            name: 'minute',
            quota: 100,
            remaining: 12,
            reset: Duration(seconds: 30),
          ),
        ]),
      );
    },
  );

  test('a figure that is no whole number of zero or more is one not stated', () {
    expect(
      readRateLimit(
        '"a";q=60;w=-60, "b";q=600;w=3600.5, "c";q=1.5, "d";q=-1, "e";q=5;w="60"',
        '"a";r=-1;t=1.5, "b";r=?1;t="30", "e";r=2;t=3',
      ),
      const RateLimitState([
        RateLimitPolicy(name: 'a', quota: 60),
        RateLimitPolicy(name: 'b', quota: 600),
        RateLimitPolicy(
          name: 'e',
          quota: 5,
          remaining: 2,
          reset: Duration(seconds: 3),
        ),
      ]),
    );
  });

  test('a quota and a remaining figure of fifteen digits are read whole', () {
    final policy = readRateLimit(
      '"month";q=999999999999999',
      '"month";r=999999999999999',
    )?.policies.single;
    expect(policy?.quota, 999999999999999);
    expect(policy?.remaining, 999999999999999);
    // Sixteen digits is no Structured Field integer, so the field is ignored whole.
    expect(readRateLimit('"month";q=9999999999999999', null), isNull);
  });

  // A `Duration` holds its microseconds in 64 bits, so a window or a reset of thirteen digits or
  // more may be longer than one holds: it reads as the longest one holds, never as a wrapped one.
  test(
    'a window and a reset longer than a Duration holds read as the longest it holds',
    () {
      const longest = Duration(seconds: 9223372036854);
      final policy = readRateLimit(
        '"month";q=1;w=999999999999999',
        '"month";r=1;t=9223372036855',
      )?.policies.single;
      expect(policy?.window, longest);
      expect(policy?.reset, longest);
      expect(
        readRateLimit(
          '"month";q=1;w=9223372036854',
          '"month";t=9223372036854',
        )?.policies.single.reset,
        longest,
      );
    },
  );
}
