import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  group('LayersSelectionEngine', () {
    test('tells its stream every change in order, and no repeat', () {
      fakeAsync((time) {
        final map = _Map();
        final engine = LayersSelectionEngine(map: map);
        final told = <LayersSelection>[];
        final subscription = engine.subscribe().listen(told.add);
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        engine.setOverlay('slopes');
        time.flushMicrotasks();
        // The terrain selected already changes nothing held, and still asks
        // the map.
        engine.setTerrain('outdoors');
        engine.setTerrain('outdoors');
        time.flushMicrotasks();
        expect(told.map((state) => state.overlay), [null, 'slopes', 'slopes']);
        expect(told.map((state) => state.terrain), [
          'shown',
          'shown',
          'outdoors',
        ]);
        expect(map.calls, [
          'overlay slopes',
          'terrain outdoors',
          'terrain outdoors',
        ]);
        unawaited(subscription.cancel());
        engine.close();
      });
    });

    test('reports a failed catalogue read and asks again for the same map', () {
      fakeAsync((time) {
        final map = _Map();
        final engine = LayersSelectionEngine(map: map);
        const failure = _Refused();
        map.reads.single.completeError(failure);
        time.flushMicrotasks();
        expect(engine.state.refusal, same(failure));
        expect(engine.state.catalogue, isNull);
        engine.configure(map);
        expect(map.reads, hasLength(2));
        map.reads.last.complete(_catalogue);
        time.flushMicrotasks();
        expect(engine.state.catalogue, _catalogue);
        expect(engine.state.refusal, isNull);
        engine.close();
      });
    });

    test('asks nothing again of a map whose catalogue landed', () {
      fakeAsync((time) {
        final map = _Map();
        final engine = LayersSelectionEngine(map: map);
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        engine.configure(map);
        expect(map.reads, hasLength(1));
        engine.close();
      });
    });

    test('takes a command that throws before its future as a refusal', () {
      fakeAsync((time) {
        final map = _Map(throwsAtOnce: true);
        final engine = LayersSelectionEngine(map: map);
        engine.toggleEnrichment('hillshade');
        time.flushMicrotasks();
        expect(engine.state.enrichments, ['hillshade']);
        expect(engine.state.refusal, isA<_Refused>());
        engine.close();
      });
    });

    test('lands nothing after it is closed, and closes its stream', () {
      fakeAsync((time) {
        final map = _Map(holdsCommands: true);
        final engine = LayersSelectionEngine(map: map);
        var isDone = false;
        final listening = engine.subscribe().listen(
          null,
          onDone: () => isDone = true,
        );
        engine.setOverlay('slopes');
        engine.close();
        map.held.single.completeError(const _Refused());
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        expect(isDone, isTrue);
        expect(engine.state.overlay, 'slopes');
        expect(engine.state.refusal, isNull);
        expect(engine.state.catalogue, isNull);
        engine.setOverlay('snow-depth');
        engine.configure(_Map());
        expect(engine.state.overlay, 'slopes');
        expect(map.calls, ['overlay slopes']);
        unawaited(listening.cancel());
      });
    });

    test('drives nothing and reads nothing with no map', () {
      fakeAsync((time) {
        final engine = LayersSelectionEngine();
        engine.setTerrain('outdoors');
        engine.toggleEnrichment('hillshade');
        time.flushMicrotasks();
        expect(engine.state.terrain, 'outdoors');
        expect(engine.state.enrichments, ['hillshade']);
        expect(engine.state.refusal, isNull);
        engine.close();
      });
    });

    // `geo.layers.selection-outcome` lands no catalogue after a refusal; this
    // holds the landing `CONTRACT-GAPS.md` answers as the native SDKs do.
    test('a catalogue that lands ends a refusal a command left standing', () {
      fakeAsync((time) {
        final map = _Map(holdsCommands: true);
        final engine = LayersSelectionEngine(map: map);
        engine.setOverlay('slopes');
        map.held.single.completeError(const _Refused());
        time.flushMicrotasks();
        expect(engine.state.refusal, isA<_Refused>());
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        expect(engine.state.catalogue, _catalogue);
        expect(engine.state.refusal, isNull);
        expect(engine.state.overlay, 'slopes');
        engine.close();
      });
    });

    // `geo.layers.selection-outcome` settles no clear and no removal; these are
    // commands a map may hold open or refuse, as `CONTRACT-GAPS.md` answers it.
    test('a map may hold a clear and a removal open, and refuse either', () {
      fakeAsync((time) {
        final map = _Map(holdsCommands: true);
        final engine = LayersSelectionEngine(map: map);
        map.reads.single.complete(_catalogue);
        engine.setOverlay('slopes');
        engine.toggleEnrichment('hillshade');
        time.flushMicrotasks();
        map.held[0].complete();
        map.held[1].complete();
        time.flushMicrotasks();
        engine.setOverlay('slopes');
        engine.toggleEnrichment('hillshade');
        time.flushMicrotasks();
        expect(map.calls, [
          'overlay slopes',
          'add hillshade',
          'overlay none',
          'remove hillshade',
        ]);
        // Held open, neither is refused, and the selection is what was asked.
        expect(engine.state.refusal, isNull);
        expect(engine.state.overlay, isNull);
        expect(engine.state.enrichments, isEmpty);
        map.held[2].completeError(const _Refused());
        time.flushMicrotasks();
        expect(engine.state.refusal, isA<_Refused>());
        expect(engine.state.overlay, isNull);
        map.held[3].completeError(const _Refused());
        time.flushMicrotasks();
        expect(engine.state.refusal, isA<_Refused>());
        expect(engine.state.enrichments, isEmpty);
        engine.close();
      });
    });

    test('holds the instant pinned through every other command and the '
        'catalogue, and drives it to the map', () {
      fakeAsync((time) {
        final map = _Map();
        final engine = LayersSelectionEngine(map: map);
        final pin = DateTime.utc(2026, 3, 15, 12);
        engine.setInstant(pin);
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        engine
          ..setTerrain('outdoors')
          ..setOverlay('slopes')
          ..toggleEnrichment('hillshade');
        time.flushMicrotasks();
        expect(engine.state.instant, pin);
        expect(engine.state.catalogue, _catalogue);
        expect(map.calls, [
          'instant 2026-03-15T12:00:00.000Z',
          'terrain outdoors',
          'overlay slopes',
          'add hillshade',
        ]);
        engine.setInstant(null);
        time.flushMicrotasks();
        expect(engine.state.instant, isNull);
        expect(map.calls.last, 'instant none');
        engine.close();
      });
    });

    test('takes an instant written in another zone as the moment it names, '
        'which changes nothing held and still asks the map', () {
      fakeAsync((time) {
        final map = _Map();
        final engine = LayersSelectionEngine(map: map);
        map.reads.single.complete(_catalogue);
        time.flushMicrotasks();
        final told = <LayersSelection>[];
        final subscription = engine.subscribe().listen(told.add);
        final pin = DateTime.utc(2026, 3, 15, 12);
        engine
          ..setInstant(pin)
          ..setInstant(pin.toLocal());
        time.flushMicrotasks();
        expect(told, hasLength(1));
        expect(map.calls, [
          'instant 2026-03-15T12:00:00.000Z',
          'instant 2026-03-15T12:00:00.000Z',
        ]);
        unawaited(subscription.cancel());
        engine.close();
      });
    });

    test('a map handed in place of another starts with none pinned', () {
      fakeAsync((time) {
        final first = _Map();
        final engine = LayersSelectionEngine(map: first);
        engine.setInstant(DateTime.utc(2026, 3, 15, 12));
        engine.configure(_Map());
        time.flushMicrotasks();
        expect(engine.state.instant, isNull);
        expect(first.calls, ['instant 2026-03-15T12:00:00.000Z']);
        engine.close();
      });
    });
  });
}

final class _Refused implements Exception {
  const _Refused();
}

final tile_schema.Layers _catalogue = tile_schema.Layers.fromJson({
  'elevation': {
    'id': 'elevation',
    'tile_size': 512,
    'url': 'https://tiles.example.invalid/elevation',
  },
  'itineraries': _overlay('itineraries'),
  'overlays': <Object?>[],
  'terrains': <Object?>[],
  'zones': _overlay('zones'),
});

Map<String, Object?> _overlay(String slug) => {
  'capabilities': {
    'client': {'timestamp': false},
    'server': {'timestamp': false},
  },
  'content_type': 'image/png',
  'id': slug,
  'locales': <String, Object?>{},
  'slug': slug,
  'sources': <Object?>[],
};

/// A map reporting it shows `shown`, which answers each command at once, or
/// holds it, or throws before it returns a future.
final class _Map implements LayersSelectionTarget {
  _Map({this.holdsCommands = false, this.throwsAtOnce = false});

  final bool holdsCommands;
  final bool throwsAtOnce;
  final List<Completer<tile_schema.Layers>> reads = [];
  final List<Completer<void>> held = [];
  final List<String> calls = [];

  @override
  String? get terrain => 'shown';

  @override
  Future<tile_schema.Layers> loadLayers() {
    final read = Completer<tile_schema.Layers>();
    reads.add(read);
    return read.future;
  }

  Future<void> _give(String call) {
    if (throwsAtOnce) throw const _Refused();
    calls.add(call);
    if (!holdsCommands) return Future.value();
    final answer = Completer<void>();
    held.add(answer);
    return answer.future;
  }

  @override
  Future<void> setTerrain([String? slug]) => _give('terrain $slug');

  @override
  Future<void> setOverlay(String slug) => _give('overlay $slug');

  @override
  Future<void> clearOverlay() => _give('overlay none');

  @override
  Future<void> addEnrichment(String slug) => _give('add $slug');

  @override
  Future<void> removeEnrichment(String slug) => _give('remove $slug');

  @override
  Future<void> setInstant(DateTime? instant) =>
      _give('instant ${instant?.toUtc().toIso8601String() ?? 'none'}');
}
