import 'dart:async';

import 'package:clock/clock.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.session.observable`: a `SessionTokenEngine` whose mint hands back the case's tokens
/// in order, each only once the runner lets it land, answered with what its snapshot and its
/// listeners report, on fake time.
///
/// A reader falls behind as a Dart reader does, by pausing its subscription.
void main() {
  conformance('transport.session.observable', (c) {
    final input = c.inputMap;
    final tokens = [
      for (final token in input['tokens'] as List<Object?>) token as String,
    ];
    final answer = onFakeTime((async) {
      final gates = <Completer<void>>[];
      var minted = 0;
      final engine = SessionTokenEngine(
        mint: () async {
          final gate = Completer<void>();
          gates.add(gate);
          await gate.future;
          if (minted >= tokens.length) fail('the engine minted too often');
          final token = tokens[minted];
          minted += 1;
          return mintedSession(
            token,
            expiresAt: clock.now().add(const Duration(hours: 1)),
            userId: '7a4e1c98-3b52-4f60-9d81-c05e2f7a83b1',
          );
        },
      );
      void land() {
        async.flushMicrotasks();
        gates.removeAt(0).complete();
        async.flushMicrotasks();
      }

      switch (input['ask']) {
        case 'read':
          return {'token': engine.snapshot.token};
        case 'observe':
          final told = <String?>[];
          final subscription = engine.subscribe().listen(
            (s) => told.add(s.token),
          );
          final before = engine.snapshot.token;
          land();
          final answer = {
            'after': engine.snapshot.token,
            'before': before,
            'notified': told.contains(tokens.first),
          };
          unawaited(subscription.cancel());
          return answer;
        case 'stable':
          final subscription = engine.subscribe().listen((_) {});
          final earlier = engine.snapshot;
          final later = engine.snapshot;
          land();
          final changed = engine.snapshot;
          unawaited(subscription.cancel());
          return {
            'changedAfterAChange': changed != later,
            'sameBetweenChanges': earlier == later,
          };
        case 'unsubscribe':
          final leaving = <String?>[];
          final staying = <String?>[];
          final first = engine.subscribe().listen((s) => leaving.add(s.token));
          final second = engine.subscribe().listen((s) => staying.add(s.token));
          land();
          final whileSubscribed = leaving.contains(tokens.first);
          final toldBefore = leaving.length;
          unawaited(first.cancel());
          engine.refresh();
          land();
          final answer = {
            'after': engine.snapshot.token,
            'notifiedAfterUnsubscribe': leaving.length > toldBefore,
            'notifiedWhileSubscribed': whileSubscribed,
            'remainingSubscriberNotified': staying.contains(tokens[1]),
          };
          unawaited(second.cancel());
          return answer;
        case 'late':
          final first = engine.subscribe().listen((_) {});
          land();
          final read = <String?>[];
          final second = engine.subscribe().listen((s) => read.add(s.token));
          async.flushMicrotasks();
          if (read.isEmpty) {
            fail('the late reader read nothing as it subscribed');
          }
          final firstRead = read.first;
          engine.refresh();
          land();
          final answer = {'firstRead': firstRead, 'lastRead': read.last};
          unawaited(first.cancel());
          unawaited(second.cancel());
          return answer;
        case 'behind':
          final read = <String?>[];
          final reader = engine.subscribe().listen((s) => read.add(s.token));
          land();
          if (read.isEmpty) fail('the reader read nothing as the first landed');
          final readBefore = read.last;
          // Falling behind is reading nothing: the subscription is paused while the second and
          // the third land, and what it reads next is what it reads once resumed.
          reader.pause();
          engine.refresh();
          land();
          engine.refresh();
          land();
          final readSoFar = read.length;
          reader.resume();
          async.flushMicrotasks();
          if (read.length == readSoFar) {
            fail('the reader read nothing on resuming');
          }
          final answer = {
            'readAfterFallingBehind': read[readSoFar],
            'readBeforeFallingBehind': readBefore,
          };
          unawaited(reader.cancel());
          return answer;
        default:
          fail('no ask is called `${input['ask']}`');
      }
    });
    expectAgrees(answer, c.expect);
  });
}
