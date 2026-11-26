import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/events/contracts/event_stream_rules.dart';
import 'package:mountaya_client/src/events/contracts/reconnect_count.dart';
import 'package:mountaya_client/src/events/rules/next_reconnect.dart';
import 'package:test/test.dart';

/// `CONTRACT-GAPS.md`, `transport.errors.retry-after`: a wait a reopen's answer names as long as a
/// `Duration` holds stays the longest wait with its draw above it, never one wrapped into another.
void main() {
  test('a named wait as long as a Duration holds is held to it, its draw '
      'wrapping nothing', () {
    const longest = Duration(seconds: 9223372036854);
    final (_, wait) = nextReconnect(
      failure: RateLimitException(retryAfter: longest),
      count: const ReconnectCount(),
      now: DateTime.utc(2026),
      rules: EventStreamRules.collaborationFeed,
      draw: 1,
    );

    expect(wait, longest);
  });
}
