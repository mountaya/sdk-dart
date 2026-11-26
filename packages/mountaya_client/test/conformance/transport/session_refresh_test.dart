import 'dart:async';

import 'package:clock/clock.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/session/rules/refresh_delay_for_lifetime.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.session.refresh`: when a token is minted again.
///
/// A case naming `consecutiveSpent` asks the spent-token wait; any other a fresh token's delay, no
/// `lifetimeMs` meaning an expiry that did not parse. A case that puts the machine to sleep is
/// walked down hop by hop, as the engine walks it: a timer runs only while the machine is awake,
/// and the wall clock moves on through the sleep. A case naming `mintEndsWith` runs a
/// `SessionTokenEngine` whose first mint ends that way, on fake time, and answers whether it called
/// the mint again once the margin passed. A case naming `mints` runs one whose mints end as listed,
/// in order, each a second after it was called, stamping each mint's call and end: `waitsMs` from
/// each end to the next call, `keepsToken` whether the source holds the token an earlier mint
/// answered once the last has ended, and `mintedAgain` whether the mint is called again in the
/// margin after that, each answered where the case states it. A cancelled mint is the application
/// aborting its own `AbortSignal` with a reason of its own, which the mint throws.
void main() {
  conformance('transport.session.refresh', (c) {
    final constants = c.fixture.constants ?? const {};
    expect(constants['refreshMarginMs'], millisecondsOf(refreshMargin));
    expect(constants['minTimerMs'], millisecondsOf(refreshFloor));
    expect(constants['maxTimerMs'], millisecondsOf(longestRefreshHop));

    final input = c.inputMap;
    if (input['mintEndsWith'] case final String ends) {
      expectAgrees({'mintedAgain': _mintedAgain(ends)}, c.expect);
      return;
    }
    if (input['mints'] case final List<Object?> mints) {
      final lifetime = input['lifetimeMs'] as num?;
      final played = _played(
        [for (final ending in mints) ending as String],
        lifetime == null
            ? const Duration(hours: 1)
            : Duration(milliseconds: lifetime.toInt()),
      );
      expectAgrees({
        for (final key in c.expectMap.keys) key: played[key],
      }, c.expect);
      if (!c.expectMap.containsKey('waitsMs')) {
        fail('a case naming mints states the waits between them');
      }
      return;
    }
    final spent = input['consecutiveSpent'] as num?;
    final lifetime = input['lifetimeMs'] as num?;
    final schedule = spent != null
        ? refreshDelayAfterSpentTokens(spent.toInt())
        : refreshDelayForLifetime(
            lifetime == null ? null : Duration(milliseconds: lifetime.toInt()),
          );
    final answer = <String, Object?>{
      'armed': schedule.isArmed,
      'delayMs': millisecondsOf(schedule.delay),
    };
    final sleepsAt = input['sleepsAtMs'] as num?;
    if (sleepsAt != null) {
      answer['awakeMsBeforeRefresh'] = millisecondsOf(
        _awakeBeforeRefresh(
          schedule.delay,
          Duration(milliseconds: sleepsAt.toInt()),
          Duration(milliseconds: (input['sleepsForMs'] as num).toInt()),
        ),
      );
    }
    expectAgrees(answer, c.expect);
  });
}

/// Walks a wait of [delay] down in hops from a mint at the epoch, the machine going to sleep once
/// it has been awake [sleepsAt] and waking [sleepsFor] later, and returns how long it was awake when
/// the next hop found the deadline passed.
Duration _awakeBeforeRefresh(
  Duration delay,
  Duration sleepsAt,
  Duration sleepsFor,
) {
  final origin = DateTime.utc(1970);
  final deadline = origin.add(delay);
  var wall = origin;
  var awake = Duration.zero;
  var slept = false;
  for (var hops = 0; hops < 10000; hops++) {
    final hop = nextRefreshHop(deadline, wall);
    if (hop == Duration.zero) return awake;
    if (!slept && awake <= sleepsAt && sleepsAt < awake + hop) {
      slept = true;
      wall = wall.add(sleepsFor);
    }
    awake += hop;
    wall = wall.add(hop);
  }
  throw StateError('the wait was never walked down');
}

/// Whether a `SessionTokenEngine` calls its mint again within [refreshMargin] of a first mint that
/// [ends]: rejecting with a failure of the application's, running past a deadline the application
/// set on its own call, or cancelled by the application through an `AbortSignal`.
bool _mintedAgain(String ends) => onFakeTime((async) {
  final cancel = AbortSignal();
  var mints = 0;
  final engine = SessionTokenEngine(
    mint: () async {
      mints += 1;
      if (mints > 1) return Completer<rest_schema.Session>().future;
      switch (ends) {
        case 'failure':
          await Future<void>.delayed(const Duration(seconds: 1));
          throw StateError('the application\'s endpoint failed');
        case 'timeout':
          return Completer<rest_schema.Session>().future.timeout(
            const Duration(seconds: 1),
          );
        case 'cancellation':
          throw await cancel.whenAborted;
        default:
          fail('no mint ends with `$ends`');
      }
    },
  );
  final subscription = engine.subscribe().listen((_) {});
  async.elapse(const Duration(seconds: 1));
  cancel.abort();
  async.flushMicrotasks();
  if (mints != 1 || engine.snapshot.error == null) {
    fail('the first mint did not end with `$ends`');
  }
  async.elapse(refreshMargin);
  unawaited(subscription.cancel());
  return mints > 1;
});

/// A reason of the application's own, which its abort of its own call names.
final class _LeftThePage {
  _LeftThePage();
}

/// Runs a `SessionTokenEngine` whose mints end as [endings] lists, in order, each a second after it
/// is called: a failure rejects, a timeout runs past a deadline the application set on its own
/// call, a spent token is one that has expired as it arrives, a healthy one lives [lifetime], and a
/// cancelled mint is the application aborting its own signal with a reason of its own.
///
/// A mint past the list never ends. Answers `waitsMs`, `keepsToken` and `mintedAgain`.
Map<String, Object?> _played(
  List<String> endings,
  Duration lifetime,
) => onFakeTime((async) {
  final calls = <Duration>[];
  final ends = <Duration>[];
  final engine = SessionTokenEngine(
    mint: () async {
      final index = calls.length;
      calls.add(async.elapsed);
      if (index >= endings.length) {
        return Completer<rest_schema.Session>().future;
      }
      const second = Duration(seconds: 1);
      try {
        switch (endings[index]) {
          case 'failure':
            await Future<void>.delayed(second);
            throw StateError("the application's endpoint failed");
          case 'timeout':
            return await Completer<rest_schema.Session>().future.timeout(
              second,
            );
          case 'spent':
            await Future<void>.delayed(second);
            return mintedSession('sess_$index', expiresAt: clock.now());
          case 'healthy':
            await Future<void>.delayed(second);
            return mintedSession(
              'sess_$index',
              expiresAt: clock.now().add(lifetime),
            );
          case 'cancelled':
            final own = AbortSignal();
            Timer(second, () => own.abort(_LeftThePage()));
            throw await own.whenAborted;
          case final other:
            fail('no mint ends with `$other`');
        }
      } finally {
        ends.add(async.elapsed);
      }
    },
  );
  final subscription = engine.subscribe().listen((_) {});
  // Long enough for every listed mint to be called and to end: the longest wait is a healthy
  // token's refresh, its lifetime less the margin, after each mint's own second. The stamps
  // are each callback's own time, whatever step the clock is walked in.
  final horizon = (lifetime + const Duration(seconds: 2)) * endings.length;
  while (ends.length < endings.length && async.elapsed < horizon) {
    async.elapse(const Duration(seconds: 30));
  }
  if (calls.length < endings.length || ends.length < endings.length) {
    fail(
      '${calls.length} of the ${endings.length} mints listed were called, '
      '${ends.length} ended',
    );
  }
  final held = engine.snapshot.token;
  final until = ends.last + refreshMargin;
  if (until > async.elapsed) async.elapse(until - async.elapsed);
  final mintedAgain =
      calls.length > endings.length && calls[endings.length] <= until;
  unawaited(subscription.cancel());
  return {
    'waitsMs': [
      for (var index = 0; index + 1 < endings.length; index++)
        millisecondsOf(calls[index + 1] - ends[index]),
    ],
    'keepsToken': held != null,
    'mintedAgain': mintedAgain,
  };
});
