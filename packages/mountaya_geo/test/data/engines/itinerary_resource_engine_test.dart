import 'dart:async';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.data.itinerary-resource` reads an engine's `state` after each step;
/// these cases read what its stream is told and what closing it does.
void main() {
  rest_schema.ItineraryWithDetails answer(String id) =>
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

  test('the stream is told each change once, in order', () async {
    final read = Completer<rest_schema.ItineraryWithDetails>();
    final engine = ItineraryResourceEngine(
      ItineraryResourceCache((_, _) => read.future),
    );
    final told = <ItineraryResource>[];
    final listening = engine.subscribe().listen(told.add);
    addTearDown(listening.cancel);

    engine.configure(ItineraryResourceCache((_, _) => read.future), 'itin');
    read.complete(answer('itin'));
    await pumpEventQueue();

    expect(told, hasLength(2));
    expect(told.first, const ItineraryResourceResolving());
    expect(told.last, isA<ItineraryResourceResolved>());
    expect(engine.state, told.last);
    engine.close();
  });

  test('a closed engine lands nothing and its stream is done', () async {
    final read = Completer<rest_schema.ItineraryWithDetails>();
    final engine = ItineraryResourceEngine(
      ItineraryResourceCache((_, _) => read.future),
      itineraryId: 'itin',
    );
    final done = engine.subscribe().toList();

    engine.close();
    read.complete(answer('itin'));
    await pumpEventQueue();

    expect(engine.state, const ItineraryResourceResolving());
    expect(await done, isEmpty);
  });

  test('two failures are two states, so each is told', () async {
    var reads = 0;
    final cache = ItineraryResourceCache((_, _) async {
      reads += 1;
      throw StateError('offline');
    });
    final engine = ItineraryResourceEngine(cache, itineraryId: 'itin');
    final told = <ItineraryResource>[];
    final listening = engine.subscribe().listen(told.add);
    addTearDown(listening.cancel);
    await pumpEventQueue();
    cache.invalidate('itin');
    await pumpEventQueue();

    expect(reads, 2, reason: 'a failure is dropped, so the next asks again');
    expect(told.whereType<ItineraryResourceFailed>(), hasLength(2));
    engine.close();
  });

  // The edges `CONTRACT-GAPS.md` answers for `geo.data.itinerary-resource`,
  // which no case states: the empty id, when an engine asks, and a failed
  // element handed a new question.
  test('an empty id is none: the engine is idle and asks nothing', () async {
    final asked = <String>[];
    final cache = ItineraryResourceCache((id, _) async {
      asked.add(id);
      return answer(id);
    });
    final engine = ItineraryResourceEngine(cache, itineraryId: '');
    expect(engine.state, const ItineraryResourceIdle());
    engine.configure(cache, '');
    await pumpEventQueue();

    expect(engine.state, const ItineraryResourceIdle());
    expect(asked, isEmpty);
    engine.close();
  });

  test('an engine built with a question asks at once, before any reader', () {
    final asked = <String>[];
    final engine = ItineraryResourceEngine(
      ItineraryResourceCache((id, _) {
        asked.add(id);
        return Completer<rest_schema.ItineraryWithDetails>().future;
      }),
      itineraryId: 'itin',
    );

    expect(asked, ['itin']);
    expect(engine.state, const ItineraryResourceResolving());
    engine.close();
  });

  test('a failed element asks again when handed a new question', () async {
    final asked = <String>[];
    final cache = ItineraryResourceCache((id, _) async {
      asked.add(id);
      if (id == 'broken') throw StateError('offline');
      return answer(id);
    });
    final engine = ItineraryResourceEngine(cache, itineraryId: 'broken');
    await pumpEventQueue();
    expect(engine.state, isA<ItineraryResourceFailed>());

    engine.configure(cache, 'itin');
    await pumpEventQueue();
    expect(engine.state, isA<ItineraryResourceResolved>());
    engine.configure(cache, 'broken');
    await pumpEventQueue();

    expect(asked, ['broken', 'itin', 'broken']);
    expect(engine.state, isA<ItineraryResourceFailed>());
    engine.close();
  });
}
