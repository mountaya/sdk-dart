import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.idempotency.key-in-use`: a keyed write whose first attempts are answered 409 coded
/// `IDEMPOTENCY_KEY_IN_USE`, answered with how many requests it sent, the wait before each repeat
/// on fake time, and the class and key of the error it raised.
void main() {
  conformance('transport.idempotency.key-in-use', (c) {
    final constants = c.fixture.constants ?? const {};
    expect(constants['minimumWaitMs'], 1000);
    expect(constants['retryAfterJitterMs'], 1000);
    final key = constants['idempotencyKey'] as String;
    final input = c.inputMap;
    final inUse = (input['inUse'] as num?)?.toInt();
    final keyInUse = Answer(
      409,
      headers: {
        if (input['retryAfterHeader'] case final String header)
          'Retry-After': header,
      },
      body: errorBody('IDEMPOTENCY_KEY_IN_USE'),
    );
    final answer = onFakeTime((async) {
      final http = ScriptedClient([
        if (inUse != null) ...[
          for (var i = 0; i < inUse; i++) keyInUse,
          Answer(201, body: emptySuccess),
        ],
      ], exhausted: inUse == null ? keyInUse : Answer(201, body: emptySuccess));
      final client = scriptedMountaya(
        http,
        retry: RetryPolicy(
          maxRetries: (input['maxRetries'] as num).toInt(),
          baseDelay: Duration.zero,
          maxDelay: Duration.zero,
        ),
        waitBudget: Duration(milliseconds: (input['maxWaitMs'] as num).toInt()),
        random: ScriptedRandom(draw: (input['random'] as num).toDouble()),
      );
      const declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'postThing',
        method: 'POST',
        path: '/v1/things',
        idempotent: false,
        timeout: Duration(seconds: 30),
        credentials: noCredentialFacts,
        declaresIdempotencyKey: true,
      );
      final error = follow(
        async,
        client.send(
          declaration,
          decodeData: keep,
          decodeMetadata: keep,
          idempotencyKey: key,
        ),
      ).error;
      for (final attempt in http.sent) {
        expect(attempt.header('Idempotency-Key'), key);
      }
      return {
        'attempts': http.sent.length,
        'class': error is MountayaException ? error.name : null,
        'idempotencyKey': error is MountayaException
            ? error.idempotencyKey
            : null,
        'waitsMs': [
          for (var i = 1; i < http.sent.length; i++)
            millisecondsOf(http.sent[i].at - http.sent[i - 1].at),
        ],
      };
    });
    expectAgrees(answer, c.expect);
  });
}
