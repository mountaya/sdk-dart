import 'dart:async';
import 'dart:collection';

import 'package:clock/clock.dart';
import 'package:http/http.dart' show RequestAbortedException;

import '../../abort/contracts/abort_signal.dart';
import '../../credentials/contracts/session_snapshot.dart';
import '../../credentials/contracts/session_token_source.dart';
import '../../generated/rest/session.dart';
import '../rules/refresh_delay_for_lifetime.dart';

/// The engine that keeps a session token fresh: it mints one through the application's own
/// endpoint, and mints the next before the token expires, never after a 401 (SPEC.md section 4).
///
/// It never mints by itself: minting exchanges a secret key, which belongs on a server, so the
/// engine is given [mint], a function calling the application's endpoint, which answers what
/// `postSession` answers: the session, holding the token, its expiry and the user it was minted
/// for.
///
/// It is read by its [snapshot], a synchronous read, and the streams its [subscribe] returns, which
/// tell each listener the snapshot it listened at, then each change, and hand one that falls behind
/// only the newest.
/// The listeners are its lifecycle: it mints only while something listens, and the last
/// subscription cancelled parks it, the token kept, so a credential nothing reads costs no call. A
/// `Mountaya` whose credential carries it listens for as long as the client is open.
///
/// ```dart
/// final sessions = SessionTokenEngine(
///   mint: () async => rest_schema.Session.fromJson(await myBackend.mintSession()),
/// );
/// final client = Mountaya(credential: .publishable(key: 'pk_…', sessionToken: .source(sessions)));
/// ```
///
/// A mint that fails is minted again on the schedule's floor, each consecutive failure doubling
/// the wait up to the margin, a `TimeoutException` included, such as `Future.timeout` throws, or
/// `AbortSignal.timeout` aborts with, for a deadline the application set on its own call: a call
/// that ran past its deadline failed like any other. A mint the application cancels is not minted
/// again: one that throws the `AbortedException` an `AbortSignal` aborted with no reason settles
/// with, the reason of its own an application aborted an `AbortSignal` with, or `package:http`'s
/// `RequestAbortedException`. It is the snapshot's last error, nothing is minting, so a request
/// waiting for a first token goes on at once, and the next mint is a [refresh]'s, a new listener's
/// or an [enable]'s.
/// The schedule reads the time through `package:clock`'s `clock` and waits in `Timer` hops that
/// re-read it, so a device that slept through its timer mints on waking.
final class SessionTokenEngine implements SessionTokenSource {
  /// An engine minting through [mint].
  SessionTokenEngine({required this.mint});

  /// The function the engine mints through.
  ///
  /// Replacing it does not mint: a function built inside a widget's `build` is a new closure every
  /// frame, and an engine that minted again on each one would call the endpoint on every rebuild.
  Future<Session> Function() mint;

  late final Stream<SessionSnapshot> _changes = Stream.multi(
    _listen,
    isBroadcast: true,
  );
  final Set<_Reader> _readers = {};
  SessionSnapshot _snapshot = const SessionSnapshot();
  bool _enabled = true;

  /// Whether a run of minting is under way: it ends where the engine stops it, and where a mint
  /// ends in cancellation.
  bool _running = false;
  int _generation = 0;
  Timer? _timer;
  Completer<void>? _sleeper;

  @override
  SessionSnapshot get snapshot => _snapshot;

  /// Each listener is told the snapshot it listened at, then each snapshot that replaces it, in
  /// order (`transport.session.observable`).
  ///
  /// Every listener has its own subscription, so one that falls behind holds back no other: while
  /// its subscription is paused it holds the newest snapshot alone, which it is handed once it
  /// resumes. Listening starts the engine minting where it is not, and the last subscription
  /// cancelled parks it.
  @override
  Stream<SessionSnapshot> subscribe() => _changes;

  /// Mints a token now, whatever the schedule says, such as after the application's user signed
  /// in.
  ///
  /// It mints only while something listens: with nothing, the next listener starts from the
  /// schedule.
  void refresh() {
    if (!_enabled || _readers.isEmpty) return;
    _stop();
    _start(mintAtOnce: true);
  }

  /// Stops minting and clears the token, its expiry, its user and the last error, so a signed-out
  /// user's credential cannot be read off the snapshot.
  void disable() {
    _enabled = false;
    _stop();
    _replace(const SessionSnapshot());
  }

  /// Lets the engine mint again, at once where something listens: after [disable], and after a
  /// mint that ended in cancellation, which stopped the minting it was part of.
  void enable() {
    _enabled = true;
    _start(mintAtOnce: false);
  }

  void _listen(MultiStreamController<SessionSnapshot> controller) {
    final reader = _Reader(controller);
    _readers.add(reader);
    controller
      ..onResume = reader.resume
      ..onCancel = () {
        reader.cancel();
        _readers.remove(reader);
        if (_readers.isEmpty) _park();
      };
    reader.tell(_snapshot);
    _start(mintAtOnce: false);
  }

  /// Starts a run of minting, where the engine is enabled, something listens and none is under
  /// way.
  void _start({required bool mintAtOnce}) {
    if (!_enabled || _running || _readers.isEmpty) return;
    _running = true;
    _generation += 1;
    unawaited(_run(_generation, mintAtOnce: mintAtOnce));
  }

  void _stop() {
    _running = false;
    _generation += 1;
    _timer?.cancel();
    _timer = null;
    final sleeper = _sleeper;
    _sleeper = null;
    if (sleeper != null && !sleeper.isCompleted) sleeper.complete();
  }

  /// Parks the engine once nothing listens, the token kept.
  ///
  /// A mint in flight is let go, so a request waiting for it goes on under the key alone.
  void _park() {
    _stop();
    if (_snapshot.isMinting) {
      _replace(
        SessionSnapshot(
          token: _snapshot.token,
          expiresAt: _snapshot.expiresAt,
          userId: _snapshot.userId,
          error: _snapshot.error,
        ),
      );
    }
  }

  Future<void> _run(int generation, {required bool mintAtOnce}) async {
    var spent = 0;
    DateTime? deadline;
    if (!mintAtOnce) {
      final held = _snapshot;
      if (held.token != null && held.expiresAt != null) {
        (deadline, spent) = _schedule(held.expiresAt, spent);
      }
    }
    while (true) {
      if (deadline != null) {
        while (true) {
          final hop = nextRefreshHop(deadline, clock.now());
          if (hop <= Duration.zero) break;
          await _sleep(hop);
          if (generation != _generation) return;
        }
      }
      final minting = mint;
      final held = _snapshot;
      if (!_write(
        generation,
        SessionSnapshot(
          token: held.token,
          expiresAt: held.expiresAt,
          userId: held.userId,
          isMinting: true,
        ),
      )) {
        return;
      }
      try {
        final session = await minting();
        if (generation != _generation) return;
        _write(
          generation,
          SessionSnapshot(
            token: session.token,
            expiresAt: session.expires_at,
            userId: session.user_id,
          ),
        );
        (deadline, spent) = _schedule(session.expires_at, spent);
      } on Object catch (failure) {
        if (generation != _generation) return;
        // A cancellation is never a failed mint, and none is minted again: the application ended
        // its own call, so the run ends here with it as the last error and nothing minting.
        final cancelled = _isCancellation(failure);
        if (cancelled) _running = false;
        final kept = _snapshot;
        _write(
          generation,
          SessionSnapshot(
            token: kept.token,
            expiresAt: kept.expiresAt,
            userId: kept.userId,
            error: failure,
          ),
        );
        if (cancelled) return;
        spent += 1;
        deadline = clock.now().add(refreshDelayAfterSpentTokens(spent).delay);
      }
    }
  }

  /// Returns when a token expiring at [expiresAt] is minted again and the run of spent tokens it
  /// leaves, counting it where it arrived already spent.
  (DateTime, int) _schedule(DateTime? expiresAt, int spent) {
    final now = clock.now();
    final planned = refreshDelayForLifetime(expiresAt?.difference(now));
    if (planned.isArmed) return (now.add(planned.delay), 0);
    final count = spent + 1;
    return (now.add(refreshDelayAfterSpentTokens(count).delay), count);
  }

  Future<void> _sleep(Duration duration) {
    final sleeper = Completer<void>();
    _sleeper = sleeper;
    _timer = Timer(duration, () {
      _timer = null;
      if (identical(_sleeper, sleeper)) _sleeper = null;
      if (!sleeper.isCompleted) sleeper.complete();
    });
    return sleeper.future;
  }

  bool _write(int generation, SessionSnapshot next) {
    if (generation != _generation) return false;
    _replace(next);
    return true;
  }

  void _replace(SessionSnapshot next) {
    _snapshot = next;
    for (final reader in List.of(_readers)) {
      reader.tell(next);
    }
  }
}

/// Whether a mint ended in the application's cancellation rather than failing: Dart's futures carry
/// no cancellation of their own, so a cancelled call throws an `AbortedException`, the reason an
/// `AbortSignal` aborts with where its abort names none, or the reason of its own the application
/// aborted one with, or `package:http`'s `RequestAbortedException`, which a request settles with
/// once its `abortTrigger` fires.
///
/// A `TimeoutException`, which `Future.timeout` throws and `AbortSignal.timeout` aborts with at a
/// deadline, is a failure.
bool _isCancellation(Object failure) =>
    failure is RequestAbortedException || isAbortCancellation(failure);

/// One listener of the engine's changes: told the snapshot it listened at, then each change in
/// order, one microtask later as a broadcast stream tells it, and holding the newest alone while
/// its subscription is paused, which it is handed on resuming.
final class _Reader {
  _Reader(this._controller);

  final MultiStreamController<SessionSnapshot> _controller;

  /// The snapshots told and not yet handed on, oldest first: the newest alone while paused.
  final Queue<SessionSnapshot> _waiting = Queue();
  bool _scheduled = false;
  bool _cancelled = false;

  /// Takes [snapshot] to hand on, in place of every one waiting while the subscription is paused.
  void tell(SessionSnapshot snapshot) {
    if (_cancelled) return;
    if (_controller.isPaused) _waiting.clear();
    _waiting.add(snapshot);
    _schedule();
  }

  /// Hands on what waits once the subscription resumes.
  void resume() => _schedule();

  /// Hands on nothing more.
  void cancel() {
    _cancelled = true;
    _waiting.clear();
  }

  void _schedule() {
    if (_scheduled || _cancelled || _waiting.isEmpty || _controller.isPaused) {
      return;
    }
    _scheduled = true;
    scheduleMicrotask(_handOn);
  }

  void _handOn() {
    _scheduled = false;
    while (_waiting.isNotEmpty && !_cancelled) {
      if (_controller.isPaused) {
        // Paused by its own handler: what it has not read yet collapses into the newest.
        final newest = _waiting.last;
        _waiting
          ..clear()
          ..add(newest);
        return;
      }
      _controller.addSync(_waiting.removeFirst());
    }
  }
}
