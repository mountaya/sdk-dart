import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/abort/contracts/abort_signal.dart'
    show abortListenerCount;
import 'package:mountaya_client/src/pagination/engines/cursor_walk.dart';
import 'package:test/test.dart';

/// A page holding the one row [row], naming [next] as the page after it.
CursorPage<String> _page(String row, {String? next}) =>
    (rows: [row], nextCursor: next, status: 200, requestId: null);

void main() {
  // A caller's signal may outlive the walk it was handed to by far, a screen's for as long as the
  // screen is shown: however the walk ends, it holds nothing on the signal.
  group("a walk lets the caller's signal go", () {
    test('once it reads the last page', () async {
      final caller = AbortSignal();
      final rows = await CursorWalk<String>(
        signal: caller,
        page: (cursor, limit, signal) async =>
            cursor == null ? _page('a', next: 'c2') : _page('b'),
      ).open().toList();
      expect(rows, ['a', 'b']);
      expect(abortListenerCount(caller), 0);
    });

    test(
      'once it ends, its subscription paused before the end is told',
      () async {
        final caller = AbortSignal();
        final subscription = CursorWalk<String>(
          signal: caller,
          page: (cursor, limit, signal) async => (
            rows: <String>[],
            nextCursor: null,
            status: 200,
            requestId: null,
          ),
        ).open().listen((_) {});
        addTearDown(subscription.cancel);
        subscription.pause();
        await pumpEventQueue();
        expect(abortListenerCount(caller), 0);
      },
    );

    test('once a page fails', () async {
      final caller = AbortSignal();
      final walk = CursorWalk<String>(
        signal: caller,
        page: (cursor, limit, signal) async => throw ConnectionException(),
      ).open();
      await expectLater(walk.toList(), throwsA(isA<ConnectionException>()));
      expect(abortListenerCount(caller), 0);
    });

    test('once its subscription is cancelled', () async {
      final caller = AbortSignal();
      final first = await CursorWalk<String>(
        signal: caller,
        page: (cursor, limit, signal) async => _page('a', next: 'c2'),
      ).open().first;
      expect(first, 'a');
      expect(abortListenerCount(caller), 0);
    });

    test('once the signal aborts it', () async {
      final caller = AbortSignal();
      final walk = CursorWalk<String>(
        signal: caller,
        page: (cursor, limit, signal) async {
          caller.abort('left');
          return _page('a', next: 'c2');
        },
      ).open();
      await expectLater(walk.toList(), throwsA('left'));
      expect(abortListenerCount(caller), 0);
    });
  });
}
