import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/events/contracts/event_role.dart';
import 'package:mountaya_client/src/events/contracts/event_stream_rules.dart';
import 'package:mountaya_client/src/events/contracts/framed.dart';
import 'package:mountaya_client/src/events/contracts/stream_vocabulary.dart';
import 'package:mountaya_client/src/events/rules/stream_reading_for.dart';
import 'package:mountaya_client/src/generated/facts.dart';
import 'package:mountaya_client/src/generated/streams.dart';
import 'package:mountaya_client/src/transport/contracts/transport_configuration.dart';
import 'package:mountaya_client/src/transport/engines/transport.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import '../../conformance/transport/streams.dart';

/// The edges of `transport.events.reconnect` and `transport.events.terminal` no case reaches, as
/// `CONTRACT-GAPS.md` answers them: which streams are editor streams, and what a reader does with an
/// event its vocabulary does not hold.
void main() {
  String? data(FramedRecord record) => record.data;

  test(
    'the two editor streams are named by hand, and the organization\'s is a list stream',
    () {
      for (final operationId in ['getItineraryEvents', 'getZoneEvents']) {
        expect(
          streamReadingFor(
            operationId,
            StreamVocabulary.collaboration,
            data,
          ).rules,
          same(EventStreamRules.collaborationEditor),
          reason: operationId,
        );
      }
      expect(
        EventStreamRules.collaborationEditor.ownArrivalIsProgress,
        isFalse,
      );
      final list = streamReadingFor(
        'getOrganizationEvents',
        StreamVocabulary.collaboration,
        data,
      );
      expect(list.rules, same(EventStreamRules.collaborationFeed));
      expect(list.rules.ownArrivalIsProgress, isTrue);
      expect(
        list
            .read(
              const FramedRecord(
                event: 'presence.snapshot',
                data: '{"members":[]}',
              ),
            )
            ?.$2,
        same(EventRole.openingSnapshot),
      );
    },
  );

  test('a stream of the collaboration union a later contract adds is a list '
      'stream, read by the union\'s vocabulary', () {
    final later = streamReadingFor(
      'getCollectionEvents',
      vocabularyOf<rest_schema.CollabStreamEvent>(),
      data,
    );

    expect(later.rules, same(EventStreamRules.collaborationFeed));
    expect(
      later
          .read(
            const FramedRecord(
              event: 'presence.snapshot',
              data: '{"members":[]}',
            ),
          )
          ?.$2,
      same(EventRole.openingSnapshot),
    );
    expect(
      later
          .read(
            const FramedRecord(
              event: 'presence.join',
              data: '{"user_id":"usr_1"}',
              id: '5-0',
            ),
          )
          ?.$2,
      same(EventRole.live),
    );
    expect(
      later.arrivingMember?.call(
        const FramedRecord(event: 'presence.join', data: '{"user_id":"usr_1"}'),
      ),
      'usr_1',
    );
  });

  test('a stream is keyed on the union its events are, never on its '
      'operation', () {
    expect(
      vocabularyOf<rest_schema.AgentRunEvent>(),
      StreamVocabulary.agentRun,
    );
    expect(
      vocabularyOf<rest_schema.CollabStreamEvent>(),
      StreamVocabulary.collaboration,
    );
    expect(vocabularyOf<EventRecord>(), StreamVocabulary.none);
    expect(vocabularyOf<String>(), StreamVocabulary.none);
  });

  test('a stream opened by its declaration is read by the union this build '
      'prints its stream with, or by none', () {
    expect(vocabularyNamed('getAgentRunEvents'), StreamVocabulary.agentRun);
    for (final operationId in [
      'getItineraryEvents',
      'getZoneEvents',
      'getOrganizationEvents',
    ]) {
      expect(
        vocabularyNamed(operationId),
        StreamVocabulary.collaboration,
        reason: operationId,
      );
    }
    expect(vocabularyNamed('getThingEvents'), StreamVocabulary.none);
  });

  test('an event its vocabulary does not hold is passed over unread', () {
    for (final (operationId, vocabulary) in [
      ('getAgentRunEvents', StreamVocabulary.agentRun),
      ('getItineraryEvents', StreamVocabulary.collaboration),
      ('getOrganizationEvents', StreamVocabulary.collaboration),
      ('getCollectionEvents', StreamVocabulary.collaboration),
    ]) {
      var reads = 0;
      final reading = streamReadingFor(operationId, vocabulary, (record) {
        reads += 1;
        return record.data;
      });
      expect(
        reading.read(
          const FramedRecord(
            event: 'a-member-a-later-tag-adds',
            data: '{}',
            id: '9-0',
          ),
        ),
        isNull,
        reason: operationId,
      );
      expect(reads, 0, reason: operationId);
    }
  });

  // sdk/SPEC.md section 12: every member of a stream's union is an ordinary event unless the
  // section names its part. The union's members are the printed ones, never a set kept by hand,
  // so a member a later tag adds, once printed, is handed to the reader and moves the position.
  group('a member the union prints and section 12 names no part of', () {
    const later = 'a-member-a-later-tag-adds';

    test('is an ordinary event of either union', () {
      for (final (operationId, vocabulary) in [
        ('getAgentRunEvents', StreamVocabulary.agentRun),
        ('getItineraryEvents', StreamVocabulary.collaboration),
        ('getOrganizationEvents', StreamVocabulary.collaboration),
      ]) {
        final reading = streamReadingFor(
          operationId,
          vocabulary,
          data,
          members: {...printedMembersOf(vocabulary), later},
        );
        final read = reading.read(
          const FramedRecord(event: later, data: '{}', id: '9-0'),
        );
        expect(read?.$1, '{}', reason: operationId);
        expect(read?.$2, same(EventRole.ordinary), reason: operationId);
        expect(read?.$2.movesPosition, isTrue, reason: operationId);
      }
    });

    test('is every member this build prints, each by its part', () {
      for (final (operationId, vocabulary) in [
        ('getAgentRunEvents', StreamVocabulary.agentRun),
        ('getOrganizationEvents', StreamVocabulary.collaboration),
      ]) {
        final members = printedMembersOf(vocabulary);
        expect(members, isNotEmpty, reason: operationId);
        final reading = streamReadingFor(operationId, vocabulary, data);
        for (final member in members) {
          final role = reading
              .read(FramedRecord(event: member, data: '{}', id: '1-0'))
              ?.$2;
          expect(
            role,
            same(switch (member) {
              'done' => EventRole.end,
              'reconnect' => EventRole.reconnect,
              'presence.snapshot' ||
              'lock.snapshot' => EventRole.openingSnapshot,
              _ when collaborationLiveFrames.contains(member) => EventRole.live,
              _ => EventRole.ordinary,
            }),
            reason: '$operationId · $member',
          );
        }
      }
      expect(
        printedMembersOf(StreamVocabulary.agentRun),
        streamEventMembers[rest_schema.AgentRunEvent],
      );
      expect(
        printedMembersOf(StreamVocabulary.collaboration),
        streamEventMembers[rest_schema.CollabStreamEvent],
      );
      expect(printedMembersOf(StreamVocabulary.none), isEmpty);
    });

    /// What the stream of the agent run's [operation] hands its listener, opened through the
    /// transport and read by [value] over the printed members and [later], its first open
    /// delivering [later] at `7-0` and closing, and the position its second open resumes from.
    ({List<Object?> values, String? resumedFrom}) opened<E>(
      E? Function(FramedRecord record) value,
    ) {
      final values = <Object?>[];
      String? resumedFrom;
      fakeAsync((async) {
        final http = ScriptedClient([
          Streamed(
            200,
            chunks: [
              (
                Duration.zero,
                utf8.encode(sse(event: later, id: '7-0', data: '{}')),
              ),
            ],
            end: const Closes(),
          ),
        ]);
        final transport = Transport(
          configuration: TransportConfiguration(
            credential: withSession,
            language: null,
            baseUrls: BaseUrls.standard,
            retry: RetryPolicy.standard,
            timeout: const Duration(seconds: 30),
            onResponse: null,
            decodeOffIsolateAbove: 1 << 20,
          ),
          httpClient: http,
          random: ScriptedRandom(draw: 1),
        );
        final operation = restOperations.firstWhere(
          (declaration) => declaration.operationId == 'getAgentRunEvents',
        );
        final subscription = transport
            .openEvents<E>(
              operation,
              reading: streamReadingFor(
                operation.operationId,
                vocabularyNamed(operation.operationId),
                value,
                members: {
                  ...printedMembersOf(StreamVocabulary.agentRun),
                  later,
                },
              ),
              pathParameters: const {'run_id': 'ru'},
            )
            .listen((frame) => values.add(frame.event), onError: (Object _) {});
        async.elapse(const Duration(seconds: 1));
        if (http.sent.length > 1) {
          resumedFrom = http.sent[1].header('Last-Event-ID');
        }
        unawaited(subscription.cancel());
      });
      return (values: values, resumedFrom: resumedFrom);
    }

    test('is handed on and moves the position, read by the printed union', () {
      final read = opened((record) {
        final data = foldedEventData(record);
        return data == null ? null : rest_schema.AgentRunEvent.fromJson(data);
      });
      expect(read.values, hasLength(1));
      expect(read.values.single, isA<rest_schema.AgentRunEvent>());
      expect(read.resumedFrom, '7-0');
    });

    test('is handed on and moves the position, read by its declaration', () {
      final read = opened(
        (record) =>
            EventRecord(data: record.data, event: record.event, id: record.id),
      );
      expect(read.values, [
        isA<EventRecord>().having((record) => record.event, 'event', later),
      ]);
      expect(read.resumedFrom, '7-0');
    });
  });
}
