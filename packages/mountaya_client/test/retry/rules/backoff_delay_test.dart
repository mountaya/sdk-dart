import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/backoff_delay.dart';
import 'package:test/test.dart';

/// `transport.retry.backoff` draws whole milliseconds in every case.
///
/// `CONTRACT-GAPS.md` carries a fractional draw as computed, in the fixture's unit; a `Duration`
/// holds it to the microsecond.
void main() {
  test('a fractional draw of the schedule is carried, to the microsecond', () {
    expect(
      backoffDelay(
        attempt: 0,
        draw: 1 / 3,
        policy: RetryPolicy.standard,
        waitBudget: RetryPolicy.standard.waitBudget,
      ),
      const Duration(microseconds: 166667),
    );
    expect(
      backoffDelay(
        attempt: 2,
        draw: 0.1234567,
        policy: RetryPolicy.standard,
        waitBudget: RetryPolicy.standard.waitBudget,
      ),
      const Duration(microseconds: 246913),
    );
  });

  test(
    'a fractional draw of the jitter above a Retry-After is carried, to the microsecond',
    () {
      expect(
        backoffDelay(
          attempt: 0,
          draw: 1 / 3,
          policy: RetryPolicy.standard,
          waitBudget: RetryPolicy.standard.waitBudget,
          retryAfter: const Duration(seconds: 2),
        ),
        const Duration(microseconds: 2333333),
      );
    },
  );

  group('a Retry-After wait as long as a Duration holds', () {
    const longest = Duration(seconds: 9223372036854);

    test('fits no budget it is longer than, its jitter wrapping nothing', () {
      expect(
        backoffDelay(
          attempt: 0,
          draw: 0.99,
          policy: RetryPolicy.standard,
          waitBudget: RetryPolicy.standard.waitBudget,
          retryAfter: longest,
        ),
        isNull,
      );
    });

    test('fits no budget that waits already spent part of', () {
      expect(
        backoffDelay(
          attempt: 1,
          draw: 0,
          policy: RetryPolicy.standard,
          waitBudget: RetryPolicy.standard.waitBudget,
          retryAfter: longest,
          waited: const Duration(seconds: 1),
        ),
        isNull,
      );
    });

    test('is held to the longest wait where its jitter would pass it', () {
      expect(
        backoffDelay(
          attempt: 0,
          draw: 1,
          policy: RetryPolicy.standard,
          waitBudget: longest,
          retryAfter: longest,
        ),
        longest,
      );
    });
  });
}
