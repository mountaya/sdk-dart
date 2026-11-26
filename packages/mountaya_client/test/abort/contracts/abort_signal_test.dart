import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/abort/contracts/abort_signal.dart'
    show
        abortHandingOn,
        abortListenerCount,
        combineAbortSignals,
        isAbortCancellation;
import 'package:test/test.dart';

void main() {
  test('an abort that names no reason settles with the default one', () {
    final signal = AbortSignal()..abort();
    expect(signal.isAborted, isTrue);
    expect(signal.reason, isA<AbortedException>());
    expect(signal.throwIfAborted, throwsA(isA<AbortedException>()));
  });

  test('a second abort keeps the first reason', () async {
    final signal = AbortSignal()
      ..abort('first')
      ..abort('second');
    expect(signal.reason, 'first');
    expect(await signal.whenAborted, 'first');
  });

  test('timeout aborts once its duration has passed', () {
    fakeAsync((async) {
      final signal = AbortSignal.timeout(const Duration(seconds: 2));
      async.elapse(const Duration(milliseconds: 1999));
      expect(signal.isAborted, isFalse);
      async.elapse(const Duration(milliseconds: 1));
      expect(signal.reason, isA<TimeoutException>());
    });
  });

  test('any aborts with the reason of the first that does', () {
    final first = AbortSignal();
    final second = AbortSignal();
    final any = AbortSignal.any([first, second]);
    second.abort('second');
    first.abort('first');
    expect(any.reason, 'second');
    expect(AbortSignal.any([AbortSignal()..abort('done')]).reason, 'done');
  });

  group('any lets every signal go once it aborts', () {
    test('with the reason of one of them', () {
      final first = AbortSignal();
      final second = AbortSignal();
      final any = AbortSignal.any([first, second]);
      expect(abortListenerCount(first), 1);
      expect(abortListenerCount(second), 1);
      second.abort('second');
      expect(any.reason, 'second');
      expect(abortListenerCount(first), 0);
      expect(abortListenerCount(second), 0);
    });

    test('aborted itself', () {
      final first = AbortSignal();
      final second = AbortSignal();
      AbortSignal.any([first, second]).abort('itself');
      expect(abortListenerCount(first), 0);
      expect(abortListenerCount(second), 0);
    });

    test('and holds none where one has already aborted', () {
      final first = AbortSignal();
      expect(
        AbortSignal.any([first, AbortSignal()..abort('done')]).reason,
        'done',
      );
      expect(abortListenerCount(first), 0);
    });
  });

  test(
    'a combined signal released before it aborts lets every signal go, and aborts with none',
    () {
      final first = AbortSignal();
      final second = AbortSignal();
      final combined = combineAbortSignals([first, second]);
      combined.release();
      expect(abortListenerCount(first), 0);
      expect(abortListenerCount(second), 0);
      first.abort('first');
      expect(combined.signal.isAborted, isFalse);
      combined.release();
    },
  );

  test('fromFuture aborts when the future completes or fails', () async {
    final completes = AbortSignal.fromFuture(Future<void>.value());
    final fails = AbortSignal.fromFuture(Future<void>.error('broke'));
    await pumpEventQueue();
    expect(completes.reason, isA<AbortedException>());
    expect(fails.reason, 'broke');
  });

  test('a reason a caller aborts with is marked its cancellation, and a '
      'deadline\'s, a future\'s failure and one handed on are not', () async {
    final own = _Own();
    final caller = AbortSignal()..abort(own);
    expect(isAbortCancellation(own), isTrue);
    expect(isAbortCancellation(caller.reason ?? Object()), isTrue);
    expect(isAbortCancellation(const AbortedException()), isTrue);
    expect(isAbortCancellation(_Own()), isFalse, reason: 'never aborted with');

    // What Dart cannot mark, and a TimeoutException whoever aborted with it.
    AbortSignal().abort('signed out');
    expect(isAbortCancellation('signed out'), isFalse);
    final late = TimeoutException('late');
    AbortSignal().abort(late);
    expect(isAbortCancellation(late), isFalse);

    // A future's failure, and a reason handed on, are marked by nothing here.
    final failure = _Own();
    final fromFuture = AbortSignal.fromFuture(Future<void>.error(failure));
    await fromFuture.whenAborted;
    expect(fromFuture.reason, same(failure));
    expect(isAbortCancellation(failure), isFalse);
    final handedOn = _Own();
    final attempt = AbortSignal();
    abortHandingOn(attempt, handedOn);
    expect(attempt.reason, same(handedOn));
    expect(isAbortCancellation(handedOn), isFalse);
    final combined = AbortSignal.any([
      AbortSignal.fromFuture(Future<void>.error(handedOn)),
    ]);
    await combined.whenAborted;
    expect(isAbortCancellation(handedOn), isFalse);
  });
}

/// A reason of a caller's own.
final class _Own implements Exception {}
