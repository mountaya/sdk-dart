import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.idempotency.answer-unavailable`: a keyed write every attempt of which is answered
/// 409 with the case's code and metadata, answered with how many requests it sent, the class it
/// raised and what that error carries of the first answer.
void main() {
  conformance('transport.idempotency.answer-unavailable', (c) {
    final input = c.inputMap;
    final metadata = input['metadata'];
    final answer = onFakeTime((async) {
      final http = ScriptedClient(
        const [],
        exhausted: Answer(
          409,
          headers: {
            if (input['retryAfterHeader'] case final String header)
              'Retry-After': header,
          },
          body: jsonBody({
            'errors': [
              {
                'message': 'scripted',
                'extensions': {'code': input['code']},
              },
            ],
            if (metadata != null) 'extensions': {'metadata': metadata},
          }),
        ),
      );
      final client = scriptedMountaya(
        http,
        retry: twoQuickRetries,
        waitBudget: input['maxWaitMs'] == null
            ? const Duration(seconds: 60)
            : Duration(milliseconds: (input['maxWaitMs'] as num).toInt()),
        random: ScriptedRandom(draw: (input['random'] as num? ?? 0).toDouble()),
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
        client.send(declaration, decodeData: keep, decodeMetadata: keep),
      ).error;
      if (error is! ApiException) fail('the call settled with $error');
      return {
        'answer': error is IdempotentAnswerUnavailableException
            ? {
                'etag': error.answer.etag,
                'location': error.answer.location,
                'status': error.answer.status,
              }
            : null,
        'attempts': http.sent.length,
        'class': error.name,
        'conflict': error is ConflictException,
      };
    });
    expectAgrees(answer, c.expect);
  });
}
