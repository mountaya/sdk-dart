import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';

/// `transport.conditional.if-match`: the `If-Match` each attempt of a conditional write sent, how
/// many were sent and how the call settled.
///
/// Every operation here declares `Idempotency-Key` too, and a tag the client has seen before the
/// call is read off a response it answered, which changes nothing the write sends.
void main() {
  conformance('transport.conditional.if-match', (c) {
    final input = c.inputMap;
    final answers = [
      for (final status in input['answers'] as List<Object?>)
        (status as num).toInt(),
    ];
    final answer = onFakeTime((async) {
      final seen = input['seenEtag'] as String?;
      final http = ScriptedClient([
        if (seen != null)
          Answer(
            200,
            headers: {'ETag': seen},
            body: jsonBody({
              'data': {'etag': seen},
            }),
          ),
        for (final status in answers)
          status == 200
              ? Answer(200, body: emptySuccess)
              : Answer(
                  status,
                  body: errorBody(switch (status) {
                    412 => 'PRECONDITION_FAILED',
                    404 => 'NOT_FOUND',
                    503 => 'SERVICE_UNAVAILABLE',
                    _ => 'SCRIPTED',
                  }),
                ),
      ]);
      final client = scriptedMountaya(http, retry: twoQuickRetries);
      if (seen != null) {
        follow(
          async,
          client.send(aRead, decodeData: keep, decodeMetadata: keep),
        );
        http.sent.clear();
      }
      final declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'patchThing',
        method: input['method'] as String,
        path: '/v1/things/{thing_id}',
        idempotent: false,
        timeout: const Duration(seconds: 30),
        credentials: noCredentialFacts,
        declaresIdempotencyKey: true,
        isConditional: input['declaresIfMatch'] == true,
      );
      final error = follow(
        async,
        client.send(
          declaration,
          decodeData: keep,
          decodeMetadata: keep,
          pathParameters: const {'thing_id': 't1'},
          ifMatch: input['ifMatch'] as String?,
        ),
      ).error;
      return {
        'attempts': http.sent.length,
        'ifMatch': [
          for (final attempt in http.sent) attempt.header('If-Match'),
        ],
        'outcome': error is MountayaException ? error.name : 'answered',
      };
    });
    expectAgrees(answer, c.expect);
  });
}
