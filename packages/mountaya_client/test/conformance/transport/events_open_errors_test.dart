import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.events.open-errors`: a stream whose open fails as the case says, answered with the
/// error that failure raised and whether it ended the stream.
///
/// An open that ends the stream raises its error from the stream. One that reopens it does not: an
/// agent run's stream is then answered the same way until it stops, after six reopens or, for a
/// 503, two minutes from the first, and raises the failure its last open failed with; and a
/// collaboration feed, which never stops on its own, is answered with a 404 on its reopen, the
/// error the case's answer raises being read off the same answer to a request.
void main() {
  conformance('transport.events.open-errors', (c) {
    final input = c.inputMap;
    final stream = input['stream'] as String;
    final status = (input['status'] as num?)?.toInt();
    final Reply reply = status == null
        ? const Drop()
        : Answer(status, body: errorBody(input['code'] as String?));
    final notFound = Answer(404, body: errorBody('NOT_FOUND'));
    final answer = onFakeTime((async) {
      final http = ScriptedClient(
        stream == 'collaboration' ? [reply, notFound] : const [],
        exhausted: reply,
      );
      final client = scriptedMountaya(
        http,
        credential: flagOf(input, 'refusedLocally') ? publishable : withSession,
        random: ScriptedRandom(draw: 1),
      );
      final events = switch (stream) {
        'agent' => client.events(
          modelOperation('getAgentRunEvents'),
          pathParameters: const {'run_id': 'ru'},
        ),
        'collaboration' => client.events(
          modelOperation('getItineraryEvents'),
          pathParameters: const {'itinerary_id': 'it'},
        ),
        _ => fail('no stream is called `$stream`'),
      };
      final raised = follow(async, events.drain<void>()).error;
      final ends = http.sent.length <= 1;
      Object? error = raised;
      if (stream == 'collaboration' && !ends) {
        final request = ScriptedClient([reply]);
        error = follow(
          async,
          scriptedMountaya(
            request,
            credential: withSession,
            retry: noRetries,
          ).send(aRead, decodeData: keep, decodeMetadata: keep),
        ).error;
      }
      if (error is! MountayaException) fail('the open raised $error');
      return {
        'class': error.name,
        'code': error is ApiException ? error.code : null,
        'ends': ends,
      };
    });
    expectAgrees(answer, c.expect);
  });
}
