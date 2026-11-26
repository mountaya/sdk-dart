import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

/// An operation that requires a session token, which a request waits for a first token to make.
const _requiresSession = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'readThing',
  method: 'GET',
  path: '/v1/things',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: true,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

Object? _keep(Object? json) => json;

/// A snapshot as a test compares it: its token and whether a mint is on its way.
(String?, bool) _read(SessionSnapshot snapshot) =>
    (snapshot.token, snapshot.isMinting);

/// An engine whose every mint answers the next of `sess_1`, `sess_2` and on, living five minutes.
SessionTokenEngine _counting(List<int> mints) => SessionTokenEngine(
  mint: () async {
    mints.add(mints.length + 1);
    return rest_schema.Session(
      token: 'sess_${mints.length}',
      expires_at: clock.now().add(const Duration(minutes: 5)),
      user_id: null,
    );
  },
);

void main() {
  group('changes', () {
    test('tell a listener the snapshot it listened at, then each change', () {
      fakeAsync((async) {
        final engine = _counting([]);
        final first = <(String?, bool)>[];
        final early = engine.subscribe().listen((s) => first.add(_read(s)));
        async.flushMicrotasks();
        expect(first, [(null, false), (null, true), ('sess_1', false)]);

        final second = <(String?, bool)>[];
        final later = engine.subscribe().listen((s) => second.add(_read(s)));
        async.flushMicrotasks();
        expect(second, [('sess_1', false)]);

        engine.refresh();
        async.flushMicrotasks();
        expect(second, [
          ('sess_1', false),
          ('sess_1', true),
          ('sess_2', false),
        ]);
        expect(first.last, ('sess_2', false));
        unawaited(early.cancel());
        unawaited(later.cancel());
      });
    });

    test('hand a listener that falls behind only the newest', () {
      fakeAsync((async) {
        final engine = _counting([]);
        final behind = <(String?, bool)>[];
        final paused = engine.subscribe().listen((s) => behind.add(_read(s)));
        final keeping = <(String?, bool)>[];
        final reading = engine.subscribe().listen((s) => keeping.add(_read(s)));
        async.flushMicrotasks();
        paused.pause();
        engine.refresh();
        async.flushMicrotasks();
        engine.refresh();
        async.flushMicrotasks();
        expect(behind, [(null, false), (null, true), ('sess_1', false)]);
        // A paused listener holds back no other, and this one listened with a mint on its way.
        expect(keeping, [
          (null, true),
          ('sess_1', false),
          ('sess_1', true),
          ('sess_2', false),
          ('sess_2', true),
          ('sess_3', false),
        ]);
        paused.resume();
        async.flushMicrotasks();
        expect(behind, [
          (null, false),
          (null, true),
          ('sess_1', false),
          ('sess_3', false),
        ]);
        unawaited(paused.cancel());
        unawaited(reading.cancel());
      });
    });

    test('hand a listener its own handler paused the newest on resuming', () {
      fakeAsync((async) {
        final engine = _counting([]);
        final told = <(String?, bool)>[];
        final subscription = engine.subscribe().listen(null);
        subscription.onData((s) {
          told.add(_read(s));
          if (told.length == 1) subscription.pause();
        });
        async.flushMicrotasks();
        expect(told, [(null, false)]);
        subscription.resume();
        async.flushMicrotasks();
        expect(told, [(null, false), ('sess_1', false)]);
        unawaited(subscription.cancel());
      });
    });
  });

  group('a mint that times out', () {
    test('is a failure, minted again on the schedule\'s floor', () {
      fakeAsync((async) {
        final started = <Duration>[];
        final origin = clock.now();
        final engine = SessionTokenEngine(
          mint: () {
            started.add(clock.now().difference(origin));
            return Completer<rest_schema.Session>().future.timeout(
              const Duration(seconds: 10),
            );
          },
        );
        final subscription = engine.subscribe().listen((_) {});
        async.elapse(const Duration(seconds: 10));
        expect(engine.snapshot.error, isA<TimeoutException>());
        expect(engine.snapshot.isMinting, isFalse);
        async.elapse(const Duration(seconds: 5));
        expect(engine.snapshot.isMinting, isTrue);
        async.elapse(const Duration(seconds: 25));
        expect(started, [
          Duration.zero,
          const Duration(seconds: 15),
          const Duration(seconds: 35),
        ]);
        unawaited(subscription.cancel());
      });
    });

    test('ran past a deadline an AbortSignal set, and is minted again', () {
      fakeAsync((async) {
        var mints = 0;
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            final signal = AbortSignal.timeout(const Duration(seconds: 2));
            throw await signal.whenAborted;
          },
        );
        final subscription = engine.subscribe().listen((_) {});
        async.elapse(const Duration(seconds: 2));
        expect(engine.snapshot.error, isA<TimeoutException>());
        async.elapse(const Duration(seconds: 5));
        expect(mints, 2);
        unawaited(subscription.cancel());
      });
    });
  });

  group('a mint that ends in cancellation', () {
    test('by package:http\'s abort, or by a reason of the application\'s own, '
        'is the last error and is not minted again', () {
      final reasons = <String, Object Function(AbortSignal signal)>{
        'RequestAbortedException': (_) => http.RequestAbortedException(
          Uri.parse('https://app.example.test/session'),
        ),
        'a reason of its own': (signal) {
          signal.abort(const _SignedOut());
          return signal.reason ?? const _SignedOut();
        },
      };
      for (final MapEntry(key: name, value: reasonOf) in reasons.entries) {
        fakeAsync((async) {
          var mints = 0;
          final signal = AbortSignal();
          final engine = SessionTokenEngine(
            mint: () async {
              mints += 1;
              await Future<void>.delayed(const Duration(seconds: 1));
              throw reasonOf(signal);
            },
          );
          final subscription = engine.subscribe().listen((_) {});
          async.elapse(const Duration(seconds: 1));
          expect(engine.snapshot.error, isNotNull, reason: name);
          expect(engine.snapshot.isMinting, isFalse, reason: name);
          async.elapse(const Duration(hours: 1));
          expect(mints, 1, reason: '$name is a cancellation');
          unawaited(subscription.cancel());
        });
      }
    });

    test('is told apart from the same failure thrown otherwise, and a '
        'TimeoutException is a failure whoever aborted with it', () {
      final failures = <String, Object Function()>{
        'a reason no signal aborted with': () => const _NeverAborted(),
        'a TimeoutException a caller aborted with': () {
          final signal = AbortSignal()
            ..abort(TimeoutException('the user waited too long'));
          return signal.reason ?? TimeoutException(null);
        },
        'a string a caller aborted with': () {
          final signal = AbortSignal()..abort('signed out');
          return signal.reason ?? 'signed out';
        },
      };
      for (final MapEntry(key: name, value: failure) in failures.entries) {
        fakeAsync((async) {
          var mints = 0;
          final engine = SessionTokenEngine(
            mint: () async {
              mints += 1;
              throw failure();
            },
          );
          final subscription = engine.subscribe().listen((_) {});
          async.elapse(const Duration(seconds: 5));
          expect(mints, 2, reason: '$name is a failed mint, minted again');
          unawaited(subscription.cancel());
        });
      }
    });

    test('is the last error, and is not minted again', () {
      fakeAsync((async) {
        var mints = 0;
        final signal = AbortSignal();
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            throw await signal.whenAborted;
          },
        );
        final subscription = engine.subscribe().listen((_) {});
        async.elapse(const Duration(seconds: 10));
        signal.abort();
        async.flushMicrotasks();
        expect(engine.snapshot.error, isA<AbortedException>());
        expect(engine.snapshot.isMinting, isFalse);
        async.elapse(const Duration(hours: 1));
        expect(mints, 1);
        unawaited(subscription.cancel());
      });
    });

    test('keeps the token held before it, and arms nothing', () {
      fakeAsync((async) {
        var mints = 0;
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            if (mints > 1) throw const AbortedException();
            return rest_schema.Session(
              token: 'sess_1',
              expires_at: clock.now().add(const Duration(minutes: 5)),
              user_id: 'u1',
            );
          },
        );
        final subscription = engine.subscribe().listen((_) {});
        async.flushMicrotasks();
        engine.refresh();
        async.flushMicrotasks();
        expect(engine.snapshot.token, 'sess_1');
        expect(engine.snapshot.userId, 'u1');
        expect(engine.snapshot.error, isA<AbortedException>());
        expect(engine.snapshot.isMinting, isFalse);
        async.elapse(const Duration(hours: 1));
        expect(mints, 2);
        unawaited(subscription.cancel());
      });
    });

    test('is minted again by a refresh, a new listener or an enable', () {
      fakeAsync((async) {
        var mints = 0;
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            throw const AbortedException();
          },
        );
        final first = engine.subscribe().listen((_) {});
        async.elapse(const Duration(minutes: 1));
        expect(mints, 1);

        engine.refresh();
        async.elapse(const Duration(minutes: 1));
        expect(mints, 2);

        final second = engine.subscribe().listen((_) {});
        async.elapse(const Duration(minutes: 1));
        expect(mints, 3);

        engine.enable();
        async.elapse(const Duration(minutes: 1));
        expect(mints, 4);
        unawaited(first.cancel());
        unawaited(second.cancel());
      });
    });

    test(
      'refuses a request waiting for a first token, with it as the cause',
      () {
        fakeAsync((async) {
          final sent = <http.BaseRequest>[];
          final engine = SessionTokenEngine(
            mint: () async {
              await Future<void>.delayed(const Duration(seconds: 2));
              throw const AbortedException();
            },
          );
          final client = Mountaya(
            credential: Credential.publishable(
              key: 'pk_test_abc',
              sessionToken: SessionToken.source(engine),
            ),
            httpClient: MockClient((request) async {
              sent.add(request);
              return http.Response('{"data":null}', 200);
            }),
          );
          Object? settled;
          unawaited(
            client
                .send(
                  _requiresSession,
                  decodeData: _keep,
                  decodeMetadata: _keep,
                )
                .then<void>(
                  (_) => settled = 'sent',
                  onError: (Object error) => settled = error,
                ),
          );
          async.elapse(const Duration(seconds: 1));
          expect(settled, isNull);
          async.elapse(const Duration(seconds: 2));
          expect(
            settled,
            isA<ConfigurationException>().having(
              (error) => error.cause,
              'cause',
              isA<AbortedException>(),
            ),
          );
          expect(sent, isEmpty);
          async.elapse(const Duration(hours: 1));
          expect(engine.snapshot.isMinting, isFalse);
          unawaited(client.close());
        });
      },
    );
  });

  test('mints before the token expires, on the schedule its expiry reads', () {
    fakeAsync((async) {
      final minted = <Duration>[];
      final start = clock.now();
      final engine = SessionTokenEngine(
        mint: () async {
          minted.add(clock.now().difference(start));
          return rest_schema.Session(
            token: 'sess_${minted.length}',
            expires_at: clock.now().add(const Duration(minutes: 5)),
            user_id: 'u1',
          );
        },
      );
      final subscription = engine.subscribe().listen((_) {});
      async.elapse(const Duration(minutes: 9));
      expect(minted, [
        Duration.zero,
        const Duration(minutes: 4),
        const Duration(minutes: 8),
      ]);
      expect(engine.snapshot.token, 'sess_3');
      expect(engine.snapshot.userId, 'u1');
      unawaited(subscription.cancel());
    });
  });

  test('a failed mint is minted again on the floor, doubling each time', () {
    fakeAsync((async) {
      final tried = <Duration>[];
      final start = clock.now();
      final engine = SessionTokenEngine(
        mint: () async {
          tried.add(clock.now().difference(start));
          throw StateError('the endpoint is down');
        },
      );
      final subscription = engine.subscribe().listen((_) {});
      async.elapse(const Duration(seconds: 36));
      expect(tried, [
        Duration.zero,
        const Duration(seconds: 5),
        const Duration(seconds: 15),
        const Duration(seconds: 35),
      ]);
      expect(engine.snapshot.error, isA<StateError>());
      expect(engine.snapshot.isMinting, isFalse);
      unawaited(subscription.cancel());
    });
  });

  // `CONTRACT-GAPS.md`: a failed mint is scheduled as a spent token is, one run counting both.
  test('a failed mint and a spent token double one wait between them', () {
    fakeAsync((async) {
      final tried = <Duration>[];
      final start = clock.now();
      final engine = SessionTokenEngine(
        mint: () async {
          tried.add(clock.now().difference(start));
          if (tried.length == 2) {
            return rest_schema.Session(
              token: 'sess_spent',
              expires_at: clock.now(),
              user_id: null,
            );
          }
          throw StateError('the endpoint is down');
        },
      );
      final subscription = engine.subscribe().listen((_) {});
      async.elapse(const Duration(seconds: 36));
      expect(tried, [
        Duration.zero,
        const Duration(seconds: 5),
        const Duration(seconds: 15),
        const Duration(seconds: 35),
      ]);
      unawaited(subscription.cancel());
    });
  });

  test(
    'mints only while something listens, and keeps the token when parked',
    () {
      fakeAsync((async) {
        var mints = 0;
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            return rest_schema.Session(
              token: 'sess_$mints',
              expires_at: clock.now().add(const Duration(minutes: 5)),
              user_id: null,
            );
          },
        );
        async.elapse(const Duration(minutes: 1));
        expect(mints, 0);
        final subscription = engine.subscribe().listen((_) {});
        async.flushMicrotasks();
        expect(mints, 1);
        unawaited(subscription.cancel());
        async.elapse(const Duration(hours: 1));
        expect(mints, 1);
        expect(engine.snapshot.token, 'sess_1');
      });
    },
  );

  test('disable clears the token, its expiry, its user and the last error', () {
    fakeAsync((async) {
      final engine = SessionTokenEngine(
        mint: () async => rest_schema.Session(
          token: 'sess_a',
          expires_at: clock.now().add(const Duration(minutes: 5)),
          user_id: 'u1',
        ),
      );
      final subscription = engine.subscribe().listen((_) {});
      async.flushMicrotasks();
      expect(engine.snapshot.token, 'sess_a');
      engine.disable();
      expect(engine.snapshot, const SessionSnapshot());
      async.elapse(const Duration(hours: 1));
      expect(engine.snapshot.token, isNull);
      engine.enable();
      async.flushMicrotasks();
      expect(engine.snapshot.token, 'sess_a');
      unawaited(subscription.cancel());
    });
  });

  test('replacing mint does not mint', () {
    fakeAsync((async) {
      var mints = 0;
      Future<rest_schema.Session> mint() async {
        mints += 1;
        return rest_schema.Session(
          token: 'sess_$mints',
          expires_at: clock.now().add(const Duration(minutes: 5)),
          user_id: null,
        );
      }

      final engine = SessionTokenEngine(mint: mint);
      final subscription = engine.subscribe().listen((_) {});
      async.flushMicrotasks();
      engine.mint = mint;
      async.elapse(const Duration(minutes: 1));
      expect(mints, 1);
      unawaited(subscription.cancel());
    });
  });

  test('a replaced mint is the one every later mint calls', () {
    fakeAsync((async) {
      final called = <String>[];
      Future<rest_schema.Session> mintBy(String who) async {
        called.add(who);
        return rest_schema.Session(
          token: 'sess_${called.length}',
          expires_at: clock.now().add(const Duration(minutes: 5)),
          user_id: null,
        );
      }

      final engine = SessionTokenEngine(mint: () => mintBy('first'));
      final subscription = engine.subscribe().listen((_) {});
      async.flushMicrotasks();
      engine.mint = () => mintBy('second');
      engine.refresh();
      async.flushMicrotasks();
      expect(called, ['first', 'second']);
      expect(engine.snapshot.token, 'sess_2');
      async.elapse(const Duration(minutes: 5));
      expect(called.last, 'second');
      unawaited(subscription.cancel());
    });
  });

  // `CONTRACT-GAPS.md`, `transport.session.refresh`, `transport.session.first-token` and
  // `transport.session.observable`: what a failed mint keeps, whether a snapshot equal to the one
  // it replaces is told, and what becomes of a mint in flight once nothing listens.
  test(
    'a failed mint keeps the token held before it until one replaces it',
    () {
      fakeAsync((async) {
        var mints = 0;
        final engine = SessionTokenEngine(
          mint: () async {
            mints += 1;
            if (mints == 2) throw StateError('the endpoint is down');
            return rest_schema.Session(
              token: 'sess_$mints',
              expires_at: clock.now().add(const Duration(minutes: 5)),
              user_id: 'u1',
            );
          },
        );
        final subscription = engine.subscribe().listen((_) {});
        async.flushMicrotasks();
        engine.refresh();
        async.flushMicrotasks();
        expect(engine.snapshot.token, 'sess_1');
        expect(engine.snapshot.userId, 'u1');
        expect(engine.snapshot.error, isA<StateError>());
        expect(engine.snapshot.isMinting, isFalse);
        async.elapse(const Duration(seconds: 5));
        expect(engine.snapshot.token, 'sess_3');
        expect(engine.snapshot.error, isNull);
        unawaited(subscription.cancel());
      });
    },
  );

  test('a snapshot equal to the one it replaces is told all the same', () {
    fakeAsync((async) {
      final engine = SessionTokenEngine(
        mint: () => Completer<rest_schema.Session>().future,
      )..disable();
      final told = <SessionSnapshot>[];
      final subscription = engine.subscribe().listen(told.add);
      async.flushMicrotasks();
      engine.disable();
      async.flushMicrotasks();
      expect(told, [const SessionSnapshot(), const SessionSnapshot()]);
      unawaited(subscription.cancel());
    });
  });

  test(
    'the last listener gone lets a mint in flight go, its answer dropped',
    () {
      fakeAsync((async) {
        final pending = Completer<rest_schema.Session>();
        final engine = SessionTokenEngine(mint: () => pending.future);
        final subscription = engine.subscribe().listen((_) {});
        async.flushMicrotasks();
        expect(engine.snapshot.isMinting, isTrue);
        unawaited(subscription.cancel());
        async.flushMicrotasks();
        expect(engine.snapshot.isMinting, isFalse);
        pending.complete(
          rest_schema.Session(
            token: 'sess_late',
            expires_at: clock.now().add(const Duration(minutes: 5)),
            user_id: null,
          ),
        );
        async.flushMicrotasks();
        expect(engine.snapshot.token, isNull);
      });
    },
  );
}

/// A reason of the application's own it aborts a mint's signal with.
final class _SignedOut implements Exception {
  const _SignedOut();
}

/// A failure of the application's own no signal aborted with.
final class _NeverAborted implements Exception {
  const _NeverAborted();
}
