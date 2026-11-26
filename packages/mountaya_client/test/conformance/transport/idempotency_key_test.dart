import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.idempotency.key`: the `Idempotency-Key` each attempt of the case's calls sent, a
/// drawn key written as a label (`k1`, `k2`) and held to the fixture's pattern, or the refusal made
/// before any request.
void main() {
  conformance('transport.idempotency.key', (c) {
    final pattern = RegExp(c.fixture.constants?['drawnKeyPattern'] as String);
    final input = c.inputMap;
    final given = input['idempotencyKey'] as String?;
    final failures = [
      for (final item in input['failures'] as List<Object?>)
        item as Map<String, Object?>,
    ];
    final calls = (input['calls'] as num).toInt();
    final answer = onFakeTime((async) {
      final http = ScriptedClient([
        for (var call = 0; call < calls; call++) ...[
          for (final failure in failures)
            if (failure['status'] == null)
              const Drop()
            else
              Answer(
                (failure['status'] as num).toInt(),
                headers: {
                  if (failure['retryAfterHeader'] case final String header)
                    'Retry-After': header,
                },
                body: errorBody(failure['code'] as String?),
              ),
          Answer(200, body: emptySuccess),
        ],
      ]);
      final client = scriptedMountaya(
        http,
        retry: twoQuickRetries,
        random: ScriptedRandom(keys: input['randomSource'] != false),
      );
      final declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'callThing',
        method: input['method'] as String,
        path: '/v1/things',
        idempotent: input['idempotent'] == true,
        timeout: const Duration(seconds: 30),
        credentials: noCredentialFacts,
        declaresIdempotencyKey: input['declaresKey'] == true,
      );
      String? refused;
      for (var call = 0; call < calls; call++) {
        final error = follow(
          async,
          client.send(
            declaration,
            decodeData: keep,
            decodeMetadata: keep,
            idempotencyKey: given,
          ),
        ).error;
        if (error is ConfigurationException) {
          refused = error.name;
          break;
        }
      }
      final labels = <String, String>{};
      return {
        'keys': [
          for (final attempt in http.sent)
            switch (attempt.header('Idempotency-Key')) {
              null => null,
              final key when key == given => key,
              final key => labels.putIfAbsent(key, () {
                expect(key, matches(pattern));
                return 'k${labels.length + 1}';
              }),
            },
        ],
        'refused': refused,
      };
    });
    expectAgrees(answer, c.expect);
  });
}
