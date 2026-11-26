import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.events.framing`: a stream opened by its declaration on a client whose first open
/// writes the case's chunks and closes, answered with the records the stream handed on and the
/// `Last-Event-ID` the reopen that follows sent, the reopen answered with a 404 that ends it.
void main() {
  conformance('transport.events.framing', (c) {
    final chunks = [
      for (final chunk in c.inputMap['chunks'] as List<Object?>)
        (Duration.zero, bytesOf(chunk)),
    ];
    final answer = onFakeTime((async) {
      final http = ScriptedClient([
        Streamed(200, chunks: chunks, end: const Closes()),
        Answer(404, body: errorBody('NOT_FOUND')),
      ]);
      final client = scriptedMountaya(http, credential: withSession);
      const declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'getThingEvents',
        method: 'GET',
        path: '/v1/things/events',
        idempotent: true,
        credentials: noCredentialFacts,
        success: SuccessKind.eventStream,
      );
      final records = <EventRecord>[];
      final settled = follow(
        async,
        client.events(declaration).forEach((frame) => records.add(frame.event)),
      );
      expect(settled.error, isA<NotFoundException>());
      expect(
        http.sent,
        hasLength(2),
        reason: 'the stream was not opened twice',
      );
      return {
        'lastEventId': http.sent[1].header('Last-Event-ID'),
        'records': [
          for (final record in records)
            {
              'data': record.data,
              'event': record.event ?? '',
              'id': record.id ?? '',
            },
        ],
      };
    });
    expectAgrees(answer, c.expect);
  });
}
