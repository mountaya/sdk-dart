import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/backoff_delay.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.retry.backoff`: the wait before the next attempt, for the draw the case names, or
/// null where that wait does not fit the call's budget.
///
/// The fixture's `defaults` and its jitter are held to the standard policy's own. Every attempt
/// before the case's is answered with a 429 naming no wait, so each waited its schedule with the
/// same draw, counted against the budget first.
///
/// A case naming `retryAfter`, an HTTP date, is played through the client's own retry loop: a
/// client of the case's policy and draw, on a clock reading `answeredAtMs` as its first attempt is
/// answered 429 with that `Retry-After`, answered with the time until it sends the next attempt,
/// or null where it sends none and the call settles with the 429's error.
void main() {
  conformance('transport.retry.backoff', (c) {
    final defaults = c.fixture.defaults ?? const {};
    const standard = RetryPolicy.standard;
    expect(defaults['maxRetries'], standard.maxRetries);
    expect(defaults['baseDelayMs'], millisecondsOf(standard.baseDelay));
    expect(defaults['maxDelayMs'], millisecondsOf(standard.maxDelay));
    expect(defaults['maxWaitMs'], millisecondsOf(standard.waitBudget));
    expect(
      c.fixture.constants?['retryAfterJitterMs'],
      millisecondsOf(retryAfterJitter),
    );

    final input = c.inputMap;
    final policy = RetryPolicy(
      baseDelay: Duration(milliseconds: (input['baseDelayMs'] as num).toInt()),
      maxDelay: Duration(milliseconds: (input['maxDelayMs'] as num).toInt()),
    );
    final budget = input['maxWaitMs'] == null
        ? standard.waitBudget
        : Duration(milliseconds: (input['maxWaitMs'] as num).toInt());
    final attempt = (input['attempt'] as num).toInt();
    final draw = (input['random'] as num).toDouble();
    if (input['retryAfter'] case final String date) {
      if (attempt != 0) fail('a dated case is played from its first attempt');
      final answeredAt = DateTime.fromMillisecondsSinceEpoch(
        (input['answeredAtMs'] as num).toInt(),
        isUtc: true,
      );
      expectAgrees(
        _waitedThroughTheLoop(policy, budget, draw, date, answeredAt),
        c.expect,
      );
      return;
    }
    var waited = Duration.zero;
    for (var earlier = 0; earlier < attempt; earlier++) {
      final wait = backoffDelay(
        attempt: earlier,
        draw: draw,
        policy: policy,
        waitBudget: budget,
        waited: waited,
      );
      if (wait == null) fail('an attempt before the case\'s was not repeated');
      waited += wait;
    }
    final seconds = input['retryAfterSeconds'] as num?;
    final delay = backoffDelay(
      attempt: attempt,
      draw: draw,
      policy: policy,
      waitBudget: budget,
      retryAfter: seconds == null ? null : Duration(seconds: seconds.toInt()),
      waited: waited,
    );
    expectAgrees(delay == null ? null : millisecondsOf(delay), c.expect);
  });
}

/// The time from the 429 naming [date] in its `Retry-After`, answered at [answeredAt] to a client
/// of [policy], [budget] and [draw], to the next attempt it sends, or `null` where it sends none.
num? _waitedThroughTheLoop(
  RetryPolicy policy,
  Duration budget,
  double draw,
  String date,
  DateTime answeredAt,
) => onFakeTime(startsAt: answeredAt, (async) {
  final http = ScriptedClient([
    Answer(
      429,
      headers: {'Retry-After': date},
      body: errorBody('RATE_LIMITED'),
    ),
    Answer(200, body: emptySuccess),
  ]);
  final client = scriptedMountaya(
    http,
    retry: RetryPolicy(
      maxRetries: 1,
      baseDelay: policy.baseDelay,
      maxDelay: policy.maxDelay,
      waitBudget: budget,
    ),
    random: ScriptedRandom(draw: draw),
  );
  final settled = follow(
    async,
    client.send(
      const OperationDeclaration(
        surface: Surface.rest,
        operationId: 'readThing',
        method: 'GET',
        path: '/v1/things',
        idempotent: true,
        timeout: Duration(seconds: 30),
        credentials: noCredentialFacts,
      ),
      decodeData: keep,
      decodeMetadata: keep,
    ),
  );
  if (http.sent.length == 1) {
    final error = settled.error;
    if (error is! RateLimitException) fail('the call settled with $error');
    return null;
  }
  if (settled.error case final error?) fail('the call failed: $error');
  return millisecondsOf(http.sent[1].at - http.sent[0].at);
});
