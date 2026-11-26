import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// One request the engine sent, held open until a test settles it.
final class _Request {
  _Request(this.input, this.signal);

  final data_schema.SearchInput input;
  final AbortSignal signal;
  final Completer<data_schema.SearchResult> answer =
      Completer<data_schema.SearchResult>();
}

/// A fetch that holds every request it is sent.
final class _Held {
  final List<_Request> sent = [];

  Future<data_schema.SearchResult> fetch(
    data_schema.SearchInput input,
    AbortSignal signal,
  ) {
    final request = _Request(input, signal);
    sent.add(request);
    return request.answer.future;
  }

  /// The branch each request sent enables, in order.
  List<String> get branches => [
    for (final request in sent)
      [
        for (final MapEntry(:key, :value)
            in request.input.targets.toJson().entries)
          if (value == true) key,
      ].join(),
  ];
}

const _place = {
  'category': 'POPULATED_PLACE',
  'name': 'Chamonix',
  'osm': {'id': '1', 'type': 'NODE'},
  'point': [6.87, 45.92],
};

data_schema.SearchResult _places(List<Map<String, Object?>> places) =>
    data_schema.SearchResult.fromJson({
      'places': {'places': places},
    });

/// A typing pause of zero, which asks a round as the query is typed.
SearchPause get _noPause =>
    SearchPause.of(Duration.zero) ?? fail('a pause of zero is a pause');

void main() {
  test('a search holding no query asks nothing and shows nothing loading', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(fetch: held.fetch),
      );
      async.flushMicrotasks();
      expect(held.sent, isEmpty);
      expect(engine.state.isSearching, isFalse);
      expect(engine.state.isSettled, isFalse);
      expect(
        engine.state.sections.map((section) => section.state),
        everyElement(SearchSectionState.settled),
      );
      expect(
        engine.state.sections.map((section) => section.id),
        searchSectionOrder,
      );
      engine.close();
    });
  });

  test('a branch listed twice is asked once, and an unknown one none', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [
            data_schema.SearchTarget.zones,
            data_schema.SearchTarget('TRAILHEADS'),
            data_schema.SearchTarget.places,
            data_schema.SearchTarget.zones,
          ],
        ),
        query: 'chamonix',
      );
      async.flushMicrotasks();
      expect(held.branches, ['zones', 'places']);
      expect(engine.state.sections.map((section) => section.id), [
        data_schema.SearchTarget.zones,
        data_schema.SearchTarget.places,
      ]);
      engine.close();
    });
  });

  test('rounds abandoned before their microtask ran send nothing', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
        pause: _noPause,
      );
      engine
        ..setQuery('c')
        ..setQuery('ch')
        ..setQuery('cha');
      async.flushMicrotasks();
      expect([for (final request in held.sent) request.input.query], ['cha']);
      engine.close();
    });
  });

  test('a round abandoned aborts the signal of each request still out', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [
            data_schema.SearchTarget.places,
            data_schema.SearchTarget.zones,
          ],
        ),
        query: 'chamonix',
        pause: _noPause,
      );
      async.flushMicrotasks();
      held.sent.first.answer.complete(_places([_place]));
      async.flushMicrotasks();
      engine.retry();
      async.flushMicrotasks();
      expect(held.sent[0].signal.isAborted, isFalse);
      expect(held.sent[1].signal.isAborted, isTrue);
      expect(held.sent.skip(2).map((request) => request.signal.isAborted), [
        false,
        false,
      ]);
      engine.close();
    });
  });

  test('a failure the fetch throws is heard after its section reads it', () {
    fakeAsync((async) {
      final held = _Held();
      final heard = <Object>[];
      SearchEngine? engine;
      final failure = StateError('offline');
      engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [
            data_schema.SearchTarget.places,
            data_schema.SearchTarget.zones,
          ],
          onError: (error) {
            expect(engine?.state.sections.first.state.failure, same(error));
            heard.add(error);
          },
        ),
        query: 'chamonix',
      );
      async.flushMicrotasks();
      held.sent[0].answer.completeError(failure);
      held.sent[1].answer.complete(
        data_schema.SearchResult.fromJson({
          'errors': [
            {'code': 'BAD_GATEWAY', 'target': 'ZONES'},
          ],
        }),
      );
      async.flushMicrotasks();
      expect(heard, [failure]);
      final reported = engine.state.sections.last.state.failure;
      expect(
        reported,
        const SearchBranchException(
          data_schema.SearchTarget.zones,
          code: data_schema.ErrorCode.badGateway,
        ),
      );
      expect(engine.state.isSettled, isTrue);
      engine.close();
    });
  });

  test('a fetch that throws as it is called fails its branch alone', () {
    fakeAsync((async) {
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: (input, signal) => throw StateError('no transport'),
          targets: const [data_schema.SearchTarget.places],
        ),
        query: 'chamonix',
      );
      async.flushMicrotasks();
      expect(engine.state.sections.single.state.failure, isA<StateError>());
      expect(engine.state.isSettled, isTrue);
      engine.close();
    });
  });

  test('a row is worded by the configuration its branch lands under', () {
    fakeAsync((async) {
      final held = _Held();
      String? words(SearchLabel label) =>
          label.kind == SearchLabelKind.placeCategory ? 'Localité' : null;
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
        query: 'chamonix',
      );
      async.flushMicrotasks();
      // A replaced word resolver asks nothing, its words read as a branch
      // lands.
      engine.configure(
        SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
          wording: SearchWording(resolveLabel: words),
        ),
      );
      async.flushMicrotasks();
      expect(held.sent, hasLength(1));
      held.sent.single.answer.complete(_places([_place]));
      async.flushMicrotasks();
      final row = engine.state.sections.single.rows.single;
      expect(row.secondary, const SearchRowText('Localité'));
      expect(row.matched, [const HighlightRange(start: 0, end: 8)]);
      engine.close();
    });
  });

  test('the language of the wording\'s units asks a fresh round', () {
    fakeAsync((async) {
      final held = _Held();
      SearchConfiguration configuration(String language) => SearchConfiguration(
        fetch: held.fetch,
        targets: const [data_schema.SearchTarget.pois],
        wording: SearchWording(units: UnitPreferences(language: language)),
      );
      final engine = SearchEngine(
        configuration: configuration('en'),
        query: 'refuge',
      );
      async.flushMicrotasks();
      engine.configure(configuration('en'));
      async.flushMicrotasks();
      expect(held.sent, hasLength(1));
      engine.configure(configuration('fr'));
      async.flushMicrotasks();
      expect(held.sent, hasLength(2));
      expect(held.sent.first.signal.isAborted, isTrue);
      engine.close();
    });
  });

  test('states is told each change once, in order, and closes', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
      );
      final told = <SearchSnapshot>[];
      var isDone = false;
      final subscription = engine.subscribe().listen(
        told.add,
        onDone: () => isDone = true,
      );
      engine.setQuery('chamonix');
      async.elapse(searchTypingPause);
      // White space around the query settled changes nothing shown.
      engine.setQuery(' chamonix');
      async.flushMicrotasks();
      held.sent.single.answer.complete(_places([_place]));
      async.flushMicrotasks();
      expect(told.map((snapshot) => snapshot.isSearching), [
        true,
        false,
        false,
      ]);
      expect(told.map((snapshot) => snapshot.isSettled), [false, false, true]);
      expect(told.last, engine.state);
      engine.close();
      async.flushMicrotasks();
      expect(isDone, isTrue);
      unawaited(subscription.cancel());
    });
  });

  test('a closed engine is inert, its round abandoned', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
        query: 'chamonix',
        isOpen: true,
        isConfined: true,
        camera: const MapViewport(center: [6.87, 45.92], zoom: 12),
      );
      async.flushMicrotasks();
      final before = engine.state;
      engine.close();
      expect(held.sent.single.signal.isAborted, isTrue);
      held.sent.single.answer.complete(_places([_place]));
      engine
        ..setQuery('zermatt')
        ..setCamera(const MapViewport(center: [7.75, 46.02], zoom: 12))
        ..retry()
        ..setConfined(false);
      async.elapse(const Duration(seconds: 1));
      expect(engine.state, before);
      expect(held.sent, hasLength(1));
    });
  });

  test('a search with no fetch asks nothing and shows the query settled', () {
    fakeAsync((async) {
      final engine = SearchEngine(query: 'chamonix');
      async.flushMicrotasks();
      expect(engine.state.query, 'chamonix');
      expect(engine.state.isSearching, isFalse);
      engine.setQuery('zermatt');
      // Until the pause ends the box owes no round, so nothing loads.
      expect(engine.state.query, 'zermatt');
      expect(
        engine.state.sections.map((section) => section.state),
        everyElement(SearchSectionState.settled),
      );
      async.elapse(searchTypingPause);
      expect(engine.state.isSearching, isFalse);
      engine.close();
    });
  });

  // `geo.search.typing-pause` refuses a typing pause below zero as the search
  // is built; these hold the refusal's form, and the pause of zero beside it.
  test('a typing pause of zero asks a round as the query is typed', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
        pause: _noPause,
      );
      engine.setQuery('chamonix');
      async.flushMicrotasks();
      expect(
        [for (final request in held.sent) request.input.query],
        ['chamonix'],
      );
      engine.close();
    });
  });

  // `geo.search.viewport-refresh` plays its pauses as stated; this holds a
  // refresh pause below zero, which `CONTRACT-GAPS.md` answers as the native
  // SDKs do: it is none.
  test('a refresh pause below zero is none: a rest asks the round again with '
      'no time passing', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
        query: 'chamonix',
        isOpen: true,
        isConfined: true,
        camera: const MapViewport(center: [6.87, 45.92], zoom: 12),
        refreshPause: const Duration(milliseconds: -350),
      );
      async.flushMicrotasks();
      held.sent.single.answer.complete(_places([_place]));
      async.flushMicrotasks();
      engine.setCamera(const MapViewport(center: [6.9, 45.95], zoom: 12));
      async.elapse(Duration.zero);
      expect(held.sent, hasLength(2));
      engine.close();
    });
  });

  // `geo.search.typing-pause` reads the snapshot that names the query in the
  // box; this holds where the text in the box is kept, which
  // `CONTRACT-GAPS.md` answers as the native SDKs do: the engine holds it.
  test('the engine holds the text as typed, and its state is what a list '
      'shows for it', () {
    fakeAsync((async) {
      final held = _Held();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: held.fetch,
          targets: const [data_schema.SearchTarget.places],
        ),
      );
      engine.setQuery(' chamonix ');
      expect(engine.query, ' chamonix ');
      // Until the pause ends, the list shows the round the query is owed.
      expect(engine.state.query, 'chamonix');
      expect(engine.state.sections.single.state, SearchSectionState.loading);
      expect(held.sent, isEmpty);
      async.elapse(searchTypingPause);
      held.sent.single.answer.complete(_places([_place]));
      async.flushMicrotasks();
      expect(engine.query, ' chamonix ');
      expect(engine.state.query, 'chamonix');
      expect(engine.state.sections.single.rows.single.title, 'Chamonix');
      engine.close();
    });
  });
}
