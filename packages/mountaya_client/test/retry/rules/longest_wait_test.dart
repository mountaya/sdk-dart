import 'package:mountaya_client/src/retry/rules/longest_wait.dart';
import 'package:test/test.dart';

void main() {
  test('the longest wait is the most whole seconds a Duration holds', () {
    expect(longestWait, const Duration(seconds: 9223372036854));
    expect(longestWait.inMicroseconds + 1000000, isNegative);
  });

  test('a count of seconds is its wait, up to the longest', () {
    expect(waitOfSeconds(0), Duration.zero);
    expect(waitOfSeconds(30), const Duration(seconds: 30));
    expect(waitOfSeconds(9223372036854), longestWait);
    expect(waitOfSeconds(9223372036855), longestWait);
    expect(waitOfSeconds(999999999999999), longestWait);
  });

  test('a wait lengthened past the longest is held to it', () {
    const second = Duration(seconds: 1);
    expect(
      lengthenedWait(const Duration(seconds: 2), second),
      const Duration(seconds: 3),
    );
    expect(lengthenedWait(longestWait - second, second), longestWait);
    expect(lengthenedWait(longestWait, second), longestWait);
  });
}
