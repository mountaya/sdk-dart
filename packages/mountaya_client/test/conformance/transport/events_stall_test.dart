import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/retry/rules/attempt_budget.dart';
import 'package:mountaya_client/src/events/contracts/event_stream_rules.dart';
import 'package:mountaya_client/src/events/rules/stream_reading_for.dart';
import 'package:mountaya_client/src/transport/contracts/transport_configuration.dart';
import 'package:mountaya_client/src/transport/engines/transport.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import 'streams.dart';

/// `transport.events.stall`: a stream opened through the reader on fake time, the open answered
/// and its stream delivering as the case says, answered with how the reader gave the first open up
/// and when, as its observer is told, or `open` where it still holds it when the case stops
/// watching.
void main() {
  conformance('transport.events.stall', (c) {
    expect(c.fixture.constants?['stallWindowMs'], millisecondsOf(stallWindow));
    expect(c.fixture.defaults?['timeoutMs'], millisecondsOf(defaultTimeout));
    final input = c.inputMap;
    final stream = input['stream'] as String;
    final timeout = (input['timeoutMs'] as num?)?.toInt();
    final answersAfter = (input['answersAfterMs'] as num?)?.toInt();
    final observedFor = (input['observedForMs'] as num?)?.toInt();
    final event = stream == 'agent'
        ? {'event': 'message-delta'}
        : {'event': 'segment.changed', 'id': '1-0'};
    final answer = onFakeTime((async) {
      final Reply reply = answersAfter == null
          ? const Never()
          : Streamed(
              200,
              after: Duration(milliseconds: answersAfter),
              chunks: [
                for (final item in input['deliveries'] as List<Object?>)
                  (
                    Duration(
                      milliseconds:
                          ((item as Map<String, Object?>)['atMs'] as num)
                              .toInt() -
                          answersAfter,
                    ),
                    switch (item['what']) {
                      'comment' => heartbeat,
                      'event' => utf8.encode(record(event)),
                      final what => fail('no delivery is called `$what`'),
                    },
                  ),
              ],
            );
      final http = ScriptedClient([reply]);
      final transport = Transport(
        configuration: TransportConfiguration(
          credential: withSession,
          language: null,
          baseUrls: BaseUrls.standard,
          retry: RetryPolicy.standard,
          timeout: timeout == null
              ? defaultTimeout
              : Duration(milliseconds: timeout),
          onResponse: null,
          decodeOffIsolateAbove: 1 << 20,
        ),
        httpClient: http,
        random: ScriptedRandom(),
      );
      final operation = modelOperation(
        stream == 'agent' ? 'getAgentRunEvents' : 'getItineraryEvents',
      );
      final started = clock.now();
      String? outcome;
      Duration? at;
      StreamSubscription<EventFrame<String>>? subscription;
      subscription = transport
          .openEvents<String>(
            operation,
            reading: streamReadingFor(
              operation.operationId,
              vocabularyNamed(operation.operationId),
              (record) => record.data,
            ),
            pathParameters: const {'run_id': 'ru', 'itinerary_id': 'it'},
            observer: (failure) {
              if (outcome != null) return;
              outcome = failure?.name ?? 'closed';
              at = clock.now().difference(started);
              unawaited(subscription?.cancel());
            },
          )
          .listen((_) {});
      async.elapse(
        observedFor == null
            ? const Duration(hours: 1)
            : Duration(milliseconds: observedFor),
      );
      unawaited(subscription.cancel());
      final settledAt = at;
      return {
        'elapsedMs': settledAt == null ? null : millisecondsOf(settledAt),
        'outcome': outcome ?? 'open',
      };
    });
    expectAgrees(answer, c.expect);
  });
}
