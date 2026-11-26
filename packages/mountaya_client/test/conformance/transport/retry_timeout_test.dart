import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.retry.timeout`: one call on fake time with the client's budget, the operation
/// declaring none of its own, answered with how many attempts were sent, how much time the call
/// took and how it settled.
///
/// A keyed case declares the `Idempotency-Key` header, so the client draws one; a case that cancels
/// the call aborts its signal at the case's instant.
void main() {
  conformance('transport.retry.timeout', (c) {
    expect(c.fixture.defaults?['timeoutMs'], 30000);
    final input = c.inputMap;
    final timeout = input['timeoutMs'] as num?;
    final answersAfter = input['answersAfterMs'] as num?;
    final abortAfter = input['abortAfterMs'] as num?;
    final answer = onFakeTime((async) {
      final http = ScriptedClient(
        const [],
        exhausted: answersAfter == null
            ? const Never()
            : Answer(
                200,
                body: emptySuccess,
                after: Duration(milliseconds: answersAfter.toInt()),
              ),
      );
      final client = scriptedMountaya(
        http,
        retry: RetryPolicy(
          maxRetries: (input['maxRetries'] as num).toInt(),
          baseDelay: Duration.zero,
          maxDelay: Duration.zero,
        ),
        timeout: timeout == null
            ? const Duration(seconds: 30)
            : Duration(milliseconds: timeout.toInt()),
      );
      final declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'callThing',
        method: 'POST',
        path: '/v1/things',
        idempotent: flagOf(input, 'idempotent'),
        credentials: noCredentialFacts,
        declaresIdempotencyKey: flagOf(input, 'keyed'),
      );
      final signal = AbortSignal();
      final reason = Exception('the caller\'s own reason');
      if (abortAfter != null) {
        async.run((_) {
          unawaited(
            Future<void>.delayed(
              Duration(milliseconds: abortAfter.toInt()),
              () => signal.abort(reason),
            ),
          );
        });
      }
      final settled = follow(
        async,
        client.send(
          declaration,
          decodeData: keep,
          decodeMetadata: keep,
          options: RequestOptions(signal: signal),
        ),
      );
      final at = settled.at;
      if (at == null) fail('the call never settled');
      final error = settled.error;
      return {
        'attempts': http.sent.length,
        'elapsedMs': millisecondsOf(at),
        'outcome': error == null ? 'answered' : nameOf(error, reason: reason),
      };
    });
    expectAgrees(answer, c.expect);
  });
}
