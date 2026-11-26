import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/abort/contracts/abort_signal.dart'
    show abortListenerCount;
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import '../../conformance/transport/streams.dart';

/// The wait between the first open's close and the second open, which the stream [open] makes on a
/// reader drawing 1, the first open delivering [text]: zero where that open made progress, the
/// schedule's first ceiling where it made none, and `null` where the reader never opened again.
Duration? _reopenedAfter(
  String text,
  Stream<Object?> Function(Mountaya client) open,
) {
  Duration? wait;
  fakeAsync((async) {
    final http = ScriptedClient([
      Streamed(
        200,
        chunks: [(Duration.zero, utf8.encode(text))],
        end: const Closes(),
      ),
    ]);
    final client = scriptedMountaya(
      http,
      credential: withSession,
      random: ScriptedRandom(draw: 1),
    );
    final subscription = open(client).listen((_) {}, onError: (Object _) {});
    async.elapse(const Duration(minutes: 1));
    final closed = http.lastActivity(0);
    if (http.sent.length > 1 && closed != null) {
      wait = http.sent[1].at - closed;
    }
    unawaited(subscription.cancel());
  });
  return wait;
}

Stream<Object?> _agentRun(Mountaya client) =>
    client.agent.runs.getAgentRunEvents(run_id: 'ru');

Stream<Object?> _editor(Mountaya client) =>
    client.studio.collab.getItineraryEvents(itinerary_id: 'it');

const OperationDeclaration _feed = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'getThingEvents',
  method: 'GET',
  path: '/v1/things/events',
  idempotent: true,
  credentials: noCredentialFacts,
  success: SuccessKind.eventStream,
);

void main() {
  test(
    "the silence clock stops while the listener's subscription is paused",
    () {
      fakeAsync((async) {
        final http = ScriptedClient([
          Streamed(
            200,
            chunks: [(Duration.zero, utf8.encode('id: 1\ndata: a\n\n'))],
          ),
        ]);
        final client = scriptedMountaya(http, credential: withSession);
        final subscription = client.events(_feed).listen((_) {});
        async.flushMicrotasks();
        subscription.pause();
        async.elapse(const Duration(minutes: 5));
        expect(http.sent, hasLength(1));
        subscription.resume();
        async.elapse(const Duration(seconds: 44));
        expect(http.sent, hasLength(1));
        async.elapse(const Duration(seconds: 2));
        expect(http.sent, hasLength(2));
        expect(http.sent[1].header('Last-Event-ID'), '1');
        unawaited(subscription.cancel());
      });
    },
  );

  test(
    'a cancelled subscription aborts the open in flight and opens nothing more',
    () {
      fakeAsync((async) {
        final http = ScriptedClient(const [Never()]);
        final client = scriptedMountaya(http, credential: withSession);
        final subscription = client.events(_feed).listen((_) {});
        async.flushMicrotasks();
        unawaited(subscription.cancel());
        async.elapse(const Duration(hours: 1));
        expect(http.sent, hasLength(1));
        expect(http.lastActivity(0), Duration.zero);
      });
    },
  );

  // SPEC.md section 4: a call's signal withdraws it, and a stream is a call. An aborted signal ends
  // the stream with its reason, as it ends a walk, wherever the reader stands.
  group("the call's signal", () {
    /// How a stream opened under a signal, the client answering with [replies], ended once [abort]
    /// aborted it on fake time: what it raised, whether it ended, how many opens it made, and when
    /// the first open last did anything.
    ({List<Object> errors, bool done, int opens, Duration? firstActivity})
    aborted(
      List<Reply> replies,
      void Function(FakeAsync async, AbortSignal signal) abort, {
      Stream<Object?> Function(Mountaya client, RequestOptions options)? open,
    }) {
      final errors = <Object>[];
      var done = false;
      var opens = 0;
      Duration? firstActivity;
      fakeAsync((async) {
        final http = ScriptedClient(replies);
        final client = scriptedMountaya(
          http,
          credential: withSession,
          random: ScriptedRandom(draw: 1),
        );
        final signal = AbortSignal();
        final options = RequestOptions(signal: signal);
        final stream = open == null
            ? client.events(_feed, options: options)
            : open(client, options);
        final listening = stream.listen(
          (_) {},
          onError: errors.add,
          onDone: () => done = true,
        );
        abort(async, signal);
        async.elapse(const Duration(hours: 1));
        // However the stream ended, it holds nothing on the signal.
        expect(abortListenerCount(signal), 0);
        opens = http.sent.length;
        firstActivity = http.lastActivity(0);
        unawaited(listening.cancel());
      });
      return (
        errors: errors,
        done: done,
        opens: opens,
        firstActivity: firstActivity,
      );
    }

    test('aborts the open in flight and ends the stream with its reason', () {
      final ended = aborted(const [Never()], (async, signal) {
        async.elapse(const Duration(seconds: 1));
        signal.abort('the caller left');
      });
      expect(ended.errors, ['the caller left']);
      expect(ended.done, isTrue);
      expect(ended.opens, 1);
      expect(ended.firstActivity, const Duration(seconds: 1));
    });

    test('ends the wait before a reopen, which is never made', () {
      final ended = aborted(
        [Answer(503, body: errorBody('SERVICE_UNAVAILABLE'))],
        (async, signal) {
          // The reader waits half a second, the schedule's first ceiling drawn whole, before the
          // feed's second open.
          async.elapse(const Duration(milliseconds: 100));
          signal.abort('the caller left');
        },
      );
      expect(ended.errors, ['the caller left']);
      expect(ended.done, isTrue);
      expect(ended.opens, 1);
    });

    test('lets the body of an open stream go', () {
      final ended = aborted(
        [
          Streamed(
            200,
            chunks: [(Duration.zero, utf8.encode('id: 1\ndata: a\n\n'))],
          ),
        ],
        (async, signal) {
          async.elapse(const Duration(seconds: 2));
          signal.abort('the caller left');
        },
      );
      expect(ended.errors, ['the caller left']);
      expect(ended.done, isTrue);
      expect(ended.opens, 1);
      expect(ended.firstActivity, const Duration(seconds: 2));
    });

    test('already aborted as the stream is listened to makes no open', () {
      final ended = aborted(
        const [Never()],
        (async, signal) {},
        open: (client, options) {
          options.signal?.abort('before it began');
          return client.agent.runs.getAgentRunEvents(
            run_id: 'ru',
            options: options,
          );
        },
      );
      expect(ended.errors, ['before it began']);
      expect(ended.done, isTrue);
      expect(ended.opens, 0);
    });

    test('is let go by a stream that ends on its own', () {
      final ended = aborted(
        [
          Streamed(
            200,
            chunks: [
              (
                Duration.zero,
                utf8.encode(
                  'event: done\nid: 1-0\ndata: {"reason":"completed"}\n\n',
                ),
              ),
            ],
          ),
        ],
        (async, signal) {
          async.elapse(const Duration(seconds: 1));
          signal.abort('after the end');
        },
        open: (client, options) =>
            client.agent.runs.getAgentRunEvents(run_id: 'ru', options: options),
      );
      expect(ended.errors, isEmpty);
      expect(ended.done, isTrue);
      expect(ended.opens, 1);
    });
  });

  test('a stream can be listened to once', () {
    final client = scriptedMountaya(ScriptedClient(const []));
    final stream = client.events(_feed);
    addTearDown(stream.listen((_) {}).cancel);
    expect(() => stream.listen((_) {}), throwsStateError);
  });

  test('a collaboration stream read as a user is a stream of its own', () {
    fakeAsync((async) {
      final http = ScriptedClient(const [Never()]);
      final client = scriptedMountaya(http, credential: withSession);
      final editor = client.studio.collab.getItineraryEvents(
        itinerary_id: 'it',
      );
      final EventStream<rest_schema.CollabStreamEvent> read = editor
          .readingAsUser('u1');
      expect(read, isNot(same(editor)));
      final subscription = read.listen((_) {});
      async.flushMicrotasks();
      expect(http.sent, hasLength(1));
      expect(http.sent.single.request.url.path, '/v1/itineraries/it/events');
      unawaited(subscription.cancel());
    });
  });

  test('a stream opened by its declaration hands on each record whole', () {
    fakeAsync((async) {
      final http = ScriptedClient([
        Streamed(
          200,
          chunks: [
            (
              Duration.zero,
              utf8.encode('event: thing.changed\nid: 7\ndata: {"a":1}\n\n'),
            ),
          ],
        ),
      ]);
      final client = scriptedMountaya(http, credential: withSession);
      final frames = <EventFrame<EventRecord>>[];
      final subscription = client.events(_feed).listen(frames.add);
      async.elapse(const Duration(seconds: 1));
      expect(frames, [
        const EventFrame(
          id: '7',
          event: EventRecord(event: 'thing.changed', data: '{"a":1}', id: '7'),
        ),
      ]);
      unawaited(subscription.cancel());
    });
  });

  test('a printed stream method reads typed events, and ends on done', () {
    fakeAsync((async) {
      final http = ScriptedClient([
        Streamed(
          200,
          chunks: [
            (
              Duration.zero,
              utf8.encode(
                'event: message\nid: 1-0\ndata: {"content":"Hi","message_index":0}\n\n'
                'event: an-event-no-reader-knows\nid: 1-1\ndata: {}\n\n'
                'event: done\nid: 1-2\ndata: {"reason":"completed"}\n\n',
              ),
            ),
          ],
        ),
      ]);
      final client = scriptedMountaya(http, credential: withSession);
      final events = <rest_schema.AgentRunEvent>[];
      var done = false;
      final ids = <String?>[];
      final listening = client.agent.runs
          .getAgentRunEvents(run_id: 'ru')
          .listen((frame) {
            events.add(frame.event);
            ids.add(frame.id);
          }, onDone: () => done = true);
      async.elapse(const Duration(seconds: 1));
      expect(done, isTrue);
      expect(events, hasLength(2));
      expect(ids, ['1-0', '1-2']);
      expect(events.first, isA<rest_schema.AgentMessageEvent>());
      expect(events.last, isA<rest_schema.AgentDoneEvent>());
      expect(http.sent, hasLength(1));
      expect(http.sent.single.request.url.path, '/v1/agent/runs/ru/events');
      expect(http.sent.single.header('Accept'), 'text/event-stream');
      unawaited(listening.cancel());
    });
  });

  // What counts toward an open's progress, where `CONTRACT-GAPS.md` answers what no case states:
  // every record that carried data is a frame, passed over or not, but a `reconnect`; a snapshot
  // counts once its kind has led the open; the reader's own `presence.join` counts nowhere.
  group('progress', () {
    const firstCeiling = Duration(milliseconds: 500);
    final delta = sse(event: 'message-delta', data: frameData['message-delta']);

    test('is not one frame of an agent run, as the fixture states', () {
      expect(_reopenedAfter(delta, _agentRun), firstCeiling);
    });

    test('counts a record the reader passes over as a frame', () {
      expect(
        _reopenedAfter(
          delta + sse(event: 'an-event-no-reader-knows', data: '{}'),
          _agentRun,
        ),
        Duration.zero,
      );
      expect(
        _reopenedAfter(
          delta + sse(event: 'message', data: 'not json'),
          _agentRun,
        ),
        Duration.zero,
      );
    });

    test('counts a snapshot its kind has already led the open with', () {
      final snapshots =
          record({'event': 'presence.snapshot'}) +
          record({'event': 'lock.snapshot'});
      expect(_reopenedAfter(snapshots, _editor), firstCeiling);
      expect(
        _reopenedAfter(
          snapshots + record({'event': 'presence.snapshot'}),
          _editor,
        ),
        Duration.zero,
      );
    });

    test("never counts the reader's own join, wherever it comes", () {
      Stream<Object?> asReader(Mountaya client) => client.studio.collab
          .getItineraryEvents(itinerary_id: 'it')
          .readingAsUser('u1');
      final own = record({'event': 'presence.join', 'userId': 'u1'});
      expect(_reopenedAfter(own, asReader), firstCeiling);
      expect(_reopenedAfter(own + own, asReader), firstCeiling);
      expect(
        _reopenedAfter(
          record({'event': 'presence.join', 'userId': 'u2'}),
          asReader,
        ),
        Duration.zero,
      );
    });
  });

  // `CONTRACT-GAPS.md`: a `reconnect` is the transport's, and no reader is handed it.
  group('a reconnect', () {
    test('is handed to no reader of an agent run, which reopens at once', () {
      fakeAsync((async) {
        final http = ScriptedClient([
          Streamed(
            200,
            chunks: [
              (
                Duration.zero,
                utf8.encode(
                  sse(event: 'message', id: '1-0', data: frameData['message']) +
                      sse(event: 'reconnect', data: frameData['reconnect']),
                ),
              ),
            ],
          ),
        ]);
        final client = scriptedMountaya(http, credential: withSession);
        final events = <rest_schema.AgentRunEvent>[];
        final subscription = client.agent.runs
            .getAgentRunEvents(run_id: 'ru')
            .listen((frame) => events.add(frame.event));
        async.elapse(const Duration(seconds: 1));
        expect(events, [isA<rest_schema.AgentMessageEvent>()]);
        expect(http.sent, hasLength(2));
        expect(http.sent[1].header('Last-Event-ID'), '1-0');
        unawaited(subscription.cancel());
      });
    });

    test('is handed to no reader of a stream opened by its declaration', () {
      fakeAsync((async) {
        final http = ScriptedClient([
          Streamed(
            200,
            chunks: [
              (
                Duration.zero,
                utf8.encode(
                  sse(event: 'thing.changed', id: '7', data: '{}') +
                      sse(event: 'reconnect', data: frameData['reconnect']),
                ),
              ),
            ],
          ),
        ]);
        final client = scriptedMountaya(http, credential: withSession);
        final events = <String?>[];
        final subscription = client
            .events(_feed)
            .listen((frame) => events.add(frame.event.event));
        async.elapse(const Duration(seconds: 1));
        expect(events, ['thing.changed']);
        expect(http.sent, hasLength(2));
        unawaited(subscription.cancel());
      });
    });
  });

  // `CONTRACT-GAPS.md`: a failure the reader reopens after is surfaced nowhere; the one that ends
  // the stream is thrown from it.
  group('a failure', () {
    List<Object> raised(Stream<Object?> Function(Mountaya client) open) {
      final errors = <Object>[];
      fakeAsync((async) {
        final http = ScriptedClient([
          const Drop(),
          Answer(503, body: errorBody('SERVICE_UNAVAILABLE')),
          Answer(404, body: errorBody('NOT_FOUND')),
        ]);
        final client = scriptedMountaya(
          http,
          credential: withSession,
          random: ScriptedRandom(draw: 1),
        );
        final listening = open(client).listen((_) {}, onError: errors.add);
        async.elapse(const Duration(minutes: 1));
        expect(http.sent, hasLength(3));
        unawaited(listening.cancel());
      });
      return errors;
    }

    test('a collaboration feed reopens after is surfaced nowhere', () {
      expect(raised(_editor), [isA<NotFoundException>()]);
    });

    test('an agent run reopens after is surfaced nowhere', () {
      expect(raised(_agentRun), [isA<NotFoundException>()]);
    });
  });

  // `CONTRACT-GAPS.md`, `transport.events.reconnect` and `transport.events.terminal`: whose arrival
  // is the reader's own, which clock an agent run's two minutes are measured on, and where an
  // event the stream's vocabulary does not hold leaves the position.
  group('the reader', () {
    test("reads as the session token's user before the one it is told", () {
      fakeAsync((async) {
        String opening(String user) =>
            record({'event': 'presence.snapshot'}) +
            record({'event': 'lock.snapshot'}) +
            record({'event': 'presence.join', 'userId': user});
        final http = ScriptedClient([
          for (final user in ['u1', 'u2'])
            Streamed(
              200,
              chunks: [(Duration.zero, utf8.encode(opening(user)))],
              end: const Closes(),
            ),
        ]);
        final client = scriptedMountaya(
          http,
          credential: Credential.publishable(
            key: 'pk_test_abc',
            sessionToken: mintedToken('sess_abc', userId: 'u1'),
          ),
          random: ScriptedRandom(draw: 1),
        );
        final subscription = client.studio.collab
            .getItineraryEvents(itinerary_id: 'it')
            .readingAsUser('u2')
            .listen((_) {});
        async.elapse(const Duration(seconds: 10));
        expect(http.sent, hasLength(3));
        // The token's user arriving is the reader's own arrival: no progress, the schedule's wait.
        expect(
          http.sent[1].at - (http.lastActivity(0) ?? Duration.zero),
          const Duration(milliseconds: 500),
        );
        // The told user arriving is another member's arrival: progress, opened again at once.
        expect(
          http.sent[2].at - (http.lastActivity(1) ?? Duration.zero),
          Duration.zero,
        );
        unawaited(subscription.cancel());
      });
    });

    test("holds an agent run's 503s to two minutes on the client's clock", () {
      fakeAsync((async) {
        var leap = Duration.zero;
        final fake = clock;
        withClock(Clock(() => fake.now().add(leap)), () {
          final http = ScriptedClient([
            Answer(503, body: errorBody('SERVICE_UNAVAILABLE')),
            Answer(503, body: errorBody('SERVICE_UNAVAILABLE')),
          ]);
          final client = scriptedMountaya(
            http,
            credential: withSession,
            random: ScriptedRandom(draw: 1),
          );
          final errors = <Object>[];
          final subscription = client.agent.runs
              .getAgentRunEvents(run_id: 'ru')
              .listen((_) {}, onError: errors.add);
          async.elapse(const Duration(milliseconds: 100));
          expect(http.sent, hasLength(1));
          // The wall clock leaps two minutes while the reader waits half a second for its next open.
          leap = const Duration(minutes: 2);
          async.elapse(const Duration(minutes: 1));
          expect(http.sent, hasLength(2));
          expect(errors, [
            isA<ServerException>().having(
              (error) => error.status,
              'status',
              503,
            ),
          ]);
          unawaited(subscription.cancel());
        });
      });
    });

    test('leaves the position before an event its vocabulary does not hold', () {
      fakeAsync((async) {
        final http = ScriptedClient([
          Streamed(
            200,
            chunks: [
              (
                Duration.zero,
                utf8.encode(
                  sse(event: 'message', id: '1-0', data: frameData['message']) +
                      sse(
                        event: 'a-member-a-later-tag-adds',
                        id: '1-1',
                        data: '{}',
                      ),
                ),
              ),
            ],
            end: const Closes(),
          ),
        ]);
        final client = scriptedMountaya(http, credential: withSession);
        final events = <rest_schema.AgentRunEvent>[];
        final subscription = client.agent.runs
            .getAgentRunEvents(run_id: 'ru')
            .listen((frame) => events.add(frame.event));
        async.elapse(const Duration(seconds: 1));
        expect(events, [isA<rest_schema.AgentMessageEvent>()]);
        // Two frames are progress on an agent run's stream, so it is opened again at once, from
        // the last record handed on.
        expect(http.sent, hasLength(2));
        expect(http.sent[1].at, Duration.zero);
        expect(http.sent[1].header('Last-Event-ID'), '1-0');
        unawaited(subscription.cancel());
      });
    });
  });
}
