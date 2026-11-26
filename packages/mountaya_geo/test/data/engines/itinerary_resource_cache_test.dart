import 'dart:async';
import 'dart:developer';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

rest_schema.ItineraryWithDetails _answer(String id) =>
    rest_schema.ItineraryWithDetails.fromJson({
      'activity_id': 'hiking',
      'count': {'groups': 0, 'segments': 0, 'waypoints': 0},
      'created_at': '1970-01-01T00:00:00.000Z',
      'created_by': {'id': 'user'},
      'etag': 'etag',
      'groups': const <Object?>[],
      'has_unpublished_changes': false,
      'id': id,
      'is_private': false,
      'is_verified': false,
      'name': id,
      'revision': 1,
      'segments': const <Object?>[],
      'status': 'draft',
      'updated_at': '1970-01-01T00:00:00.000Z',
      'waypoints': const <Object?>[],
    });

/// A cache over a source that answers at once, counting the reads of each id
/// in [reads].
ItineraryResourceCache _counting(Map<String, int> reads) =>
    ItineraryResourceCache((id, _) async {
      reads[id] = (reads[id] ?? 0) + 1;
      return _answer(id);
    });

/// An engine over [cache] asking about [itineraryId] that nothing but the
/// answer holds, built in a frame of its own so no local of the test keeps it.
@pragma('vm:never-inline')
WeakReference<ItineraryResourceEngine> _letGo(
  ItineraryResourceCache cache,
  String itineraryId,
) => WeakReference(ItineraryResourceEngine(cache, itineraryId: itineraryId));

/// Allocates until the VM has run two full collections past the barrier it
/// stood at, so an object unreachable at the start has been collected.
Future<void> _collectGarbage() async {
  final barrier = reachabilityBarrier;
  final ballast = <List<Object?>>[];
  for (var round = 0; reachabilityBarrier < barrier + 2; round += 1) {
    if (round == 100000) fail('the VM ran no full collection');
    ballast.add(List<Object?>.filled(100000, null));
    if (ballast.length > 32) ballast.removeAt(0);
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('an engine watching an answer is asked again by an invalidation, and '
      'a closed one at once no more', () async {
    final reads = <String, int>{};
    final cache = _counting(reads);
    final watching = ItineraryResourceEngine(cache, itineraryId: 'kept');
    final closed = ItineraryResourceEngine(cache, itineraryId: 'closed');
    await pumpEventQueue();
    closed.close();

    cache.invalidate();
    await pumpEventQueue();

    expect(reads, {'kept': 2, 'closed': 1});
    expect(watching.state, isA<ItineraryResourceResolved>());
    watching.close();
  });

  test('an engine let go of without a close is not kept alive by the cache, '
      'and the engines still held are asked again', () async {
    final reads = <String, int>{};
    final cache = _counting(reads);
    final kept = ItineraryResourceEngine(cache, itineraryId: 'kept');
    final abandoned = _letGo(cache, 'abandoned');
    // The reads land, so no read in flight holds an engine.
    await pumpEventQueue();
    expect(reads, {'kept': 1, 'abandoned': 1});

    await _collectGarbage();
    expect(abandoned.target, isNull);

    cache.invalidate();
    await pumpEventQueue();
    expect(reads, {'kept': 2, 'abandoned': 1});
    expect(kept.state, isA<ItineraryResourceResolved>());
    kept.close();
  });

  // The edges `CONTRACT-GAPS.md` answers for `geo.data.itinerary-cache`,
  // which no case states: who an invalidation asks again and in which order,
  // and what a read in flight does about the bound.
  group('the edges no case states', () {
    test('a failed engine is asked again by an invalidation, showing its '
        'failure until the answer lands', () async {
      final held = _Held();
      final cache = ItineraryResourceCache(held.read);
      final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
      held.failRead(0);
      await pumpEventQueue();
      final failed = engine.state;
      expect(failed, isA<ItineraryResourceFailed>());

      cache.invalidate('itin');
      await pumpEventQueue();
      expect(held.ids, ['itin', 'itin']);
      expect(engine.state, same(failed));

      held.answer(1);
      await pumpEventQueue();
      expect(engine.state, isA<ItineraryResourceResolved>());
      engine.close();
    });

    test('an invalidation asks again in the order each engine began to '
        'watch, and never for an idle one', () async {
      final held = _Held();
      final cache = ItineraryResourceCache(held.read);
      final first = ItineraryResourceEngine(cache, itineraryId: 'zeta');
      final idle = ItineraryResourceEngine(cache);
      final second = ItineraryResourceEngine(cache, itineraryId: 'alpha');
      held
        ..answer(0)
        ..answer(1);
      await pumpEventQueue();

      cache.invalidate();
      await pumpEventQueue();
      expect(held.ids, ['zeta', 'alpha', 'zeta', 'alpha']);
      expect(idle.state, const ItineraryResourceIdle());
      for (final engine in [first, idle, second]) {
        engine.close();
      }
    });

    test('a read in flight counts toward the bound, and one dropped still '
        'lands for its engine and is not kept', () async {
      final held = _Held();
      final cache = ItineraryResourceCache(held.read);
      final first = ItineraryResourceEngine(cache, itineraryId: 'i-0');
      final others = [
        for (var index = 1; index <= ItineraryResourceCache.capacity; index++)
          ItineraryResourceEngine(cache, itineraryId: 'i-$index'),
      ];
      expect(held.ids, hasLength(ItineraryResourceCache.capacity + 1));

      held.answer(0);
      await pumpEventQueue();
      expect(first.state, isA<ItineraryResourceResolved>());

      final later = ItineraryResourceEngine(cache, itineraryId: 'i-0');
      expect(held.ids, hasLength(ItineraryResourceCache.capacity + 2));
      expect(held.ids.last, 'i-0');
      expect(later.state, const ItineraryResourceResolving());
      for (final engine in [first, ...others, later]) {
        engine.close();
      }
    });

    test('the failure of a read an invalidation dropped evicts nothing that '
        'replaced it', () async {
      final held = _Held();
      final cache = ItineraryResourceCache(held.read);
      final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
      cache.invalidate('itin');
      expect(held.ids, ['itin', 'itin']);
      held.answer(1);
      await pumpEventQueue();
      held.failRead(0);
      await pumpEventQueue();
      expect(engine.state, isA<ItineraryResourceResolved>());

      final joining = ItineraryResourceEngine(cache, itineraryId: 'itin');
      expect(joining.state, isA<ItineraryResourceResolved>());
      expect(held.ids, ['itin', 'itin']);
      engine.close();
      joining.close();
    });
  });
}

/// A source holding every read it is sent open until a test settles it, the
/// reads recorded in the order sent.
final class _Held {
  final List<(String, Completer<rest_schema.ItineraryWithDetails>)> _sent = [];

  /// The ids of the reads sent, in order.
  List<String> get ids => [for (final (id, _) in _sent) id];

  Future<rest_schema.ItineraryWithDetails> read(
    String itineraryId,
    rest_schema.ReadSurface? surface,
  ) {
    final completer = Completer<rest_schema.ItineraryWithDetails>();
    _sent.add((itineraryId, completer));
    return completer.future;
  }

  /// Answers the read numbered [read], counted from 0 in the order sent.
  void answer(int read) {
    final (id, completer) = _sent[read];
    completer.complete(_answer(id));
  }

  /// Fails the read numbered [read].
  void failRead(int read) =>
      _sent[read].$2.completeError(StateError('offline'));
}
