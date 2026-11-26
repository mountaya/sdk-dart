import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import 'streams.dart';

/// `transport.events.terminal`: the case's frames read off one open of the agent run's stream or of
/// an itinerary's collaboration feed, opened by the model's declaration, answered with where the
/// stream ended and how, what it surfaced, the events it handed the reader by name, and whether and
/// from where it opened the stream again, the reopen answered with a 404 that ends it.
///
/// A case naming `handlerFailsAt` has the reader's own handler throw on the frame at that index of
/// `frames`, which ends its `await for`, and with it the stream; the frame it fails on was handed.
void main() {
  conformance('transport.events.terminal', (c) {
    final input = c.inputMap;
    final stream = input['stream'] as String;
    final frames = [
      for (final frame in input['frames'] as List<Object?>)
        frame as Map<String, Object?>,
    ];
    final text = frames
        .map(
          (frame) => sse(
            event: frame['event'] as String?,
            id: frame['id'] as String?,
            data: frame.containsKey('data') ? jsonEncode(frame['data']) : null,
          ),
        )
        .join();
    final failsAt = (input['handlerFailsAt'] as num?)?.toInt();
    final answer = onFakeTime((async) {
      final http = ScriptedClient([
        Streamed(
          200,
          chunks: [(Duration.zero, utf8.encode(text))],
          end: const Closes(),
        ),
        Answer(404, body: errorBody('NOT_FOUND')),
      ]);
      final client = scriptedMountaya(http, credential: withSession);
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
      final surfaced = <String>[];
      final handed = <String>[];
      String? reason;
      Future<void> read() async {
        await for (final EventFrame(event: record) in events) {
          // A record that names no event is a `message`, as an event stream reads one.
          handed.add(record.event ?? 'message');
          if (failsAt != null && handed.length - 1 == failsAt) {
            throw const _HandlerFailure();
          }
          final data = jsonDecode(record.data) as Map<String, Object?>;
          switch (record.event) {
            case 'error':
              surfaced.add(data['code'] as String);
            case 'budget-exhausted':
              surfaced.add('budget-exhausted');
            case 'done':
              reason = data['reason'] as String;
          }
        }
      }

      final settled = follow(async, read());
      final error = settled.error;
      if (error != null &&
          error is! _HandlerFailure &&
          error is! NotFoundException) {
        fail('the stream raised $error');
      }
      var endedAt = -1;
      if (stream == 'agent' && reason != null) {
        endedAt = frames.indexWhere((frame) => frame['event'] == 'done');
        if (endedAt < 0) {
          fail('the stream ended with no `done` among its frames');
        }
      }
      final reopened = http.sent.length > 1;
      return {
        'endedAt': endedAt < 0 ? null : endedAt,
        'handed': handed,
        'reason': reason,
        'reopened': reopened,
        'resumedFrom': reopened ? http.sent[1].header('Last-Event-ID') : null,
        'surfaced': surfaced,
      };
    });
    expectAgrees(answer, c.expect);
  });
}

/// The failure of the reader's own handler, none of the stream's.
final class _HandlerFailure implements Exception {
  const _HandlerFailure();
}
