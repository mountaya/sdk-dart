import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

String _text(Map<String, Object?> map, String key) => switch (map[key]) {
  final String value => value,
  final other => fail('`$key` is no text: $other'),
};

String? _optionalText(Map<String, Object?> map, String key) =>
    switch (map[key]) {
      null => null,
      final String value => value,
      final other => fail('`$key` is no text: $other'),
    };

double _number(Map<String, Object?> map, String key) => switch (map[key]) {
  final num value => value.toDouble(),
  final other => fail('`$key` is no number: $other'),
};

int _whole(Map<String, Object?> map, String key) => switch (map[key]) {
  final int value => value,
  final double value when value == value.truncateToDouble() => value.toInt(),
  final other => fail('`$key` is no whole number: $other'),
};

bool _flag(Map<String, Object?> map, String key) => switch (map[key]) {
  null => false,
  final bool value => value,
  final other => fail('`$key` is no flag: $other'),
};

Map<String, Object?> _object(Object? value, String what) => switch (value) {
  final Map<String, Object?> map => map,
  final other => fail('$what is no object: $other'),
};

List<Object?> _list(Map<String, Object?> map, String key) => switch (map[key]) {
  final List<Object?> list => list,
  final other => fail('`$key` is no list: $other'),
};

List<String> _texts(Map<String, Object?> map, String key) => [
  for (final item in _list(map, key))
    switch (item) {
      final String text => text,
      final other => fail('an item of `$key` is no text: $other'),
    },
];

List<double> _numbers(Object? value, String what) => switch (value) {
  final List<Object?> list => [
    for (final item in list)
      switch (item) {
        final num number => number.toDouble(),
        final other => fail('an item of $what is no number: $other'),
      },
  ],
  final other => fail('$what is no list of numbers: $other'),
};

List<double>? _optionalNumbers(Map<String, Object?> map, String key) =>
    map[key] == null ? null : _numbers(map[key], '`$key`');

/// A branch as the fixtures name it, the search input's member, `places`,
/// read as the target it upper-cases to.
data_schema.SearchTarget _branch(String name) =>
    data_schema.SearchTarget(name.toUpperCase());

/// A branch written back as the fixtures name it.
String _branchName(data_schema.SearchTarget branch) => branch.toLowerCase();

/// A camera a case writes, `{center, zoom}`, or none for null or no camera.
MapViewport? _camera(Object? written) {
  if (written == null) return null;
  final camera = _object(written, 'a camera');
  return MapViewport(
    center: _numbers(camera['center'], '`center`'),
    zoom: _number(camera, 'zoom'),
  );
}

/// A cap a case states, failing a case that states one no search takes.
SearchLimit? _limit(Map<String, Object?> map) {
  if (map['limit'] == null) return null;
  final value = _whole(map, 'limit');
  return SearchLimit.of(value) ??
      fail('the cap $value is no cap a search takes');
}

/// A reader's unit preferences a case writes, English and metric where it
/// leaves one out.
UnitPreferences _units(Object? written) {
  final units = _object(written, '`units`');
  return UnitPreferences(
    language: _optionalText(units, 'language') ?? 'en',
    length: UnitLength(_optionalText(units, 'length') ?? 'metric'),
  );
}

/// Holds a fixture's constant [key] to [value], the one Geo publishes.
void _holdConstant(FixtureCase c, String key, Object? value) {
  final constants =
      c.fixture.constants ?? fail('the fixture states no constants');
  expectAgrees(value, constants[key], reason: 'constants.$key');
}

/// One request a search sent: its input, the answer it waits for, and whether
/// a step settled it.
final class _Held {
  _Held(this.input);

  final data_schema.SearchInput input;
  final Completer<data_schema.SearchResult> answer =
      Completer<data_schema.SearchResult>();
  bool isDone = false;
}

/// A search's fetch that records every request and holds it open until a
/// step answers it, fails it or reports its branch failed, and records each
/// request the engine aborted while it was still open.
final class _Transport {
  final List<_Held> sent = [];
  final Set<int> cancelled = {};

  Future<data_schema.SearchResult> fetch(
    data_schema.SearchInput input,
    AbortSignal signal,
  ) {
    final index = sent.length;
    final held = _Held(input);
    sent.add(held);
    unawaited(
      signal.whenAborted.then((_) {
        if (!held.isDone) cancelled.add(index);
      }),
    );
    return held.answer.future;
  }

  _Held _open(int index) {
    if (index < 0 || index >= sent.length) {
      fail('request $index was never sent');
    }
    final held = sent[index];
    if (held.isDone) fail('request $index was settled already');
    held.isDone = true;
    return held;
  }

  void answer(int index, List<String> names) {
    final held = _open(index);
    held.answer.complete(
      _answerOf(_branchOf(held.input), names, reported: false),
    );
  }

  void report(int index, String code) {
    final held = _open(index);
    held.answer.complete(
      _answerOf(_branchOf(held.input), const [], reported: true, code: code),
    );
  }

  void failRequest(int index) {
    _open(index).answer.completeError(StateError('request $index failed'));
  }

  /// Fails every request still open, so nothing waits for ever once a case
  /// ends.
  void release() {
    for (final held in sent) {
      if (held.answer.isCompleted) continue;
      held.answer.completeError(StateError('released'));
    }
  }
}

/// The one branch [input] enables.
data_schema.SearchTarget _branchOf(data_schema.SearchInput input) {
  final targets = input.targets;
  final enabled = [
    if (targets.places == true) data_schema.SearchTarget.places,
    if (targets.pois == true) data_schema.SearchTarget.pois,
    if (targets.ways == true) data_schema.SearchTarget.ways,
    if (targets.itineraries == true) data_schema.SearchTarget.itineraries,
    if (targets.collections == true) data_schema.SearchTarget.collections,
    if (targets.zones == true) data_schema.SearchTarget.zones,
  ];
  if (enabled.length != 1) {
    fail('a request enables ${enabled.length} branches');
  }
  return enabled.first;
}

/// What the Data API answers a request for [branch] with: one result per name
/// of [names], each titled by its name, or, where [reported], the API
/// reporting the branch failed with [code].
data_schema.SearchResult _answerOf(
  data_schema.SearchTarget branch,
  List<String> names, {
  required bool reported,
  String code = 'BAD_GATEWAY',
}) {
  if (reported) {
    return data_schema.SearchResult.fromJson({
      'errors': [
        {
          'code': code,
          'message': '${_branchName(branch)} failed',
          'target': branch,
        },
      ],
    });
  }
  Map<String, Object?> osm(int index) => {
    'id': '$index',
    'key': 'place',
    'type': 'NODE',
    'value': 'city',
  };
  const point = [6.87, 45.92];
  final named = names.indexed.toList();
  return data_schema.SearchResult.fromJson(switch (branch) {
    data_schema.SearchTarget.places => {
      'places': {
        'places': [
          for (final (index, name) in named)
            {
              'category': 'POPULATED_PLACE',
              'label': '',
              'name': name,
              'osm': osm(index),
              'point': point,
            },
        ],
      },
    },
    data_schema.SearchTarget.pois => {
      'pois': {
        'pois': [
          for (final (index, name) in named)
            {
              'category': 'HUT',
              'name': name,
              'osm': osm(index),
              'point': point,
            },
        ],
      },
    },
    data_schema.SearchTarget.ways => {
      'ways': {
        'ways': [
          for (final (index, name) in named)
            {
              'activityCompatible': <String>[],
              'highway': 'path',
              'name': name,
              'osm': osm(index),
              'point': point,
            },
        ],
      },
    },
    data_schema.SearchTarget.itineraries => {
      'itineraries': {
        'count': names.length,
        'itineraries': [
          for (final (index, name) in named)
            {'id': 'itinerary-$index', 'name': name},
        ],
      },
    },
    data_schema.SearchTarget.collections => {
      'collections': {
        'count': names.length,
        'collections': [
          for (final (index, name) in named)
            {'id': 'collection-$index', 'name': name},
        ],
      },
    },
    data_schema.SearchTarget.zones => {
      'zones': {
        'count': names.length,
        'zones': [
          for (final (index, name) in named)
            {'id': 'zone-$index', 'name': name},
        ],
      },
    },
    _ => <String, Object?>{},
  });
}

/// What the list shows, as the fixtures write a snapshot.
Map<String, Object?> _shown(SearchSnapshot snapshot, int asked) => {
  'asked': asked,
  'fallback': snapshot.hasFallenBack,
  'query': snapshot.query,
  'searching': snapshot.isSearching,
  'sections': [
    for (final section in snapshot.sections)
      {
        'id': _branchName(section.id),
        'rows': [for (final row in section.rows) row.title],
        'state': _stateName(section.state),
      },
  ],
  'settled': snapshot.isSettled,
};

/// A section's state as the fixtures name it.
String _stateName(SearchSectionState state) => state.isLoading
    ? 'loading'
    : state.isSettled
    ? 'settled'
    : 'error';

/// A request as the fixtures write one, `{kind, input}`: the members it sends,
/// through the Data API's own encoder, its `targets` holding the one branch it
/// enables.
Map<String, Object?> _written(data_schema.SearchInput input) => {
  'input': {
    for (final MapEntry(:key, :value) in input.toJson().entries)
      key: key == 'targets'
          ? {
              for (final flag in _object(value, '`targets`').entries)
                if (flag.value == true) flag.key: true,
            }
          : value,
  },
  'kind': 'search',
};

/// Everything a script answers: every request sent, the requests abandoned
/// while still open, and what the list showed once the search was built and
/// after each step; or [refused], the search refused as it was built, having
/// sent and shown nothing.
typedef _Played = ({
  List<data_schema.SearchInput> requests,
  List<int> cancelled,
  List<Map<String, Object?>> snapshots,
  bool refused,
  List<Map<String, Object?>> failed,
  List<Object?> handed,
});

/// Builds the search [input] states and plays its `steps` on a virtual clock,
/// each step played to rest; a step `together` plays the steps it holds as
/// one, letting nothing rest between them.
_Played _play(Map<String, Object?> input) => fakeAsync((async) {
  final transport = _Transport();
  // A search built with a failure handler hands it each failure, in order.
  final handed = <Object>[];
  var configuration = SearchConfiguration(
    fetch: transport.fetch,
    onError: input['handler'] == true ? handed.add : null,
    language: switch (_optionalText(input, 'language')) {
      final String language => data_schema.Language(language),
      null => null,
    },
    limit: _limit(input),
    targets: input.containsKey('targets')
        ? [for (final name in _texts(input, 'targets')) _branch(name)]
        : searchSectionOrder,
  );
  // A pause below zero is no `SearchPause`, so the search it would set up is
  // refused before any engine is built.
  final pause = input['pause'] == null
      ? SearchPause.standard
      : SearchPause.of(
          Duration(microseconds: (_number(input, 'pause') * 1000).round()),
        );
  if (pause == null) {
    async.flushMicrotasks();
    if (transport.sent.isNotEmpty) fail('a refused search sent a request');
    return (
      requests: const <data_schema.SearchInput>[],
      cancelled: const <int>[],
      snapshots: const <Map<String, Object?>>[],
      refused: true,
      failed: const <Map<String, Object?>>[],
      handed: const <Object?>[],
    );
  }
  final engine = SearchEngine(
    configuration: configuration,
    query: _optionalText(input, 'query') ?? '',
    camera: _camera(input['camera']),
    isOpen: _flag(input, 'open'),
    isConfined: _flag(input, 'scoped'),
    pause: pause,
  );
  async.flushMicrotasks();
  final snapshots = [_shown(engine.state, transport.sent.length)];
  final steps = input.containsKey('steps')
      ? _list(input, 'steps')
      : const <Object?>[];
  void play(Map<String, Object?> step) {
    switch (_text(step, 'step')) {
      case 'type':
        engine.setQuery(_text(step, 'query'));
      case 'wait':
        async.elapse(
          Duration(microseconds: (_number(step, 'ms') * 1000).round()),
        );
      case 'answer':
        transport.answer(_whole(step, 'request'), _texts(step, 'names'));
      case 'fail':
        transport.failRequest(_whole(step, 'request'));
      case 'report':
        transport.report(
          _whole(step, 'request'),
          _optionalText(step, 'code') ?? 'BAD_GATEWAY',
        );
      case 'configure':
        configuration = SearchConfiguration(
          fetch: configuration.fetch,
          language: step.containsKey('language')
              ? switch (_optionalText(step, 'language')) {
                  final String language => data_schema.Language(language),
                  null => null,
                }
              : configuration.language,
          limit: step.containsKey('limit') ? _limit(step) : configuration.limit,
          targets: step.containsKey('targets')
              ? [for (final name in _texts(step, 'targets')) _branch(name)]
              : configuration.targets,
          wording: step.containsKey('units')
              ? SearchWording(
                  units: _units(step['units']),
                  resolveLabel: configuration.wording.resolveLabel,
                )
              : configuration.wording,
          onError: configuration.onError,
        );
        engine.configure(configuration);
      case 'scope':
        engine.setConfined(_flag(step, 'scoped'));
      case 'open':
        engine.setOpen(_flag(step, 'open'));
      case 'retry':
        engine.retry();
      case 'move':
        engine.setCamera(_camera(step['camera']));
      case 'together':
        for (final held in _list(step, 'steps')) {
          play(_object(held, 'a step'));
        }
      case final other:
        fail('`$other` is no step');
    }
  }

  for (final item in steps) {
    play(_object(item, 'a step'));
    async.flushMicrotasks();
    snapshots.add(_shown(engine.state, transport.sent.length));
  }
  final cancelled = transport.cancelled.toList()..sort();
  final failed = [
    for (final section in engine.state.sections)
      if (section.state.failure case final failure?)
        {'code': _codeOf(failure), 'id': _branchName(section.id)},
  ];
  final told = [for (final failure in handed) _codeOf(failure)];
  engine.close();
  transport.release();
  async.flushMicrotasks();
  return (
    requests: [for (final held in transport.sent) held.input],
    cancelled: cancelled,
    snapshots: snapshots,
    refused: false,
    failed: failed,
    handed: told,
  );
});

/// The code a branch's failure holds: the API's, where it reported the branch
/// failed, and none for a request that failed.
String? _codeOf(Object failure) => switch (failure) {
  SearchBranchException(:final code) => code,
  _ => null,
};

/// Plays an engine fixture's script and answers as the fixtures expect:
/// `refused` alone where the search was refused as it was built.
Map<String, Object?> _playedScript(FixtureCase c) {
  final played = _play(c.inputMap);
  if (played.refused) return {'refused': true};
  return {
    'cancelled': played.cancelled,
    'requests': [for (final input in played.requests) _written(input)],
    'snapshots': played.snapshots,
    if (c.inputMap['handler'] == true) ...{
      'failed': played.failed,
      'handed': played.handed,
    },
  };
}

/// A row as `geo/search-rows.json` writes one: its `matched` runs as the text
/// each covers, and every member it does not state absent.
Map<String, Object?> _row(SearchRow row) => {
  if (row.activities.isNotEmpty) 'activities': row.activities,
  'id': row.id,
  if (row.matched.isNotEmpty)
    'matched': [
      for (final range in row.matched)
        row.title.substring(range.start, range.end),
    ],
  'payload': _payload(row.payload),
  if (row.secondary case final secondary?) 'secondary': _secondary(secondary),
  'title': row.title,
};

Map<String, Object?> _secondary(SearchRowSecondary secondary) =>
    switch (secondary) {
      SearchRowText(:final text) => {'kind': 'text', 'text': text},
      SearchRowMetric(:final distance, :final ascent) => {
        'ascent': ascent,
        'distance': distance,
        'kind': 'metric',
      },
      SearchRowCount(:final itineraries) => {
        'itineraries': itineraries,
        'kind': 'count',
      },
      _ => fail('`$secondary` is no second line the fixture writes'),
    };

Map<String, Object?> _payload(SearchRowPayload payload) => switch (payload) {
  SearchPlacePayload(:final point, :final bounds) => {
    'bounds': ?bounds,
    'kind': 'place',
    'point': point,
  },
  SearchPoiPayload(:final point, :final category) => {
    'category': ?category,
    'kind': 'poi',
    'point': point,
  },
  SearchWayPayload(:final anchor, :final bounds, :final coordinates) => {
    'anchor': anchor,
    'bounds': ?bounds,
    'coordinates': ?coordinates,
    'kind': 'way',
  },
  SearchItineraryPayload(:final itineraryId, :final bounds, :final start) => {
    'bounds': ?bounds,
    'itineraryId': itineraryId,
    'kind': 'itinerary',
    'start': ?start,
  },
  SearchCollectionPayload(
    :final collectionId,
    :final name,
    :final description,
    :final isPrivate,
  ) =>
    {
      'collectionId': collectionId,
      'description': description,
      'isPrivate': isPrivate,
      'kind': 'collection',
      'name': name,
    },
  SearchZonePayload(:final zoneId, :final point, :final bounds) => {
    'bounds': ?bounds,
    'kind': 'zone',
    'point': ?point,
    'zoneId': zoneId,
  },
  _ => fail('`$payload` is no payload the fixture writes'),
};

/// A case's `wording`, none where it states none: `words` by kind and value,
/// which the resolver answers, and `units`, English and metric where they
/// leave one out.
SearchWording _wording(Object? written) {
  if (written == null) return const SearchWording();
  final wording = _object(written, '`wording`');
  final words = <String, Map<String, String>>{
    for (final kind in _object(
      wording['words'] ?? const <String, Object?>{},
      '`words`',
    ).entries)
      kind.key: {
        for (final value in _object(kind.value, '`${kind.key}`').entries)
          value.key: switch (value.value) {
            final String word => word,
            final other => fail(
              'the word for `${value.key}` is no text: $other',
            ),
          },
      },
  };
  return SearchWording(
    units: wording['units'] == null ? null : _units(wording['units']),
    resolveLabel: (label) => words[label.kind.name]?[label.value],
  );
}

/// A hut of no name [distance] meters away at [elevation] meters, titled by
/// what it is.
data_schema.POI _hut(double elevation, double distance) =>
    data_schema.POI.fromJson({
      'category': 'HUT',
      'distanceMeters': distance,
      'elevation': elevation,
      'name': '',
      'osm': {'id': '1', 'type': 'NODE'},
      'point': [6.85, 45.85],
    });

/// A picked row's payload as `geo/search-pick.json` writes it.
SearchRowPayload _pickedPayload(Map<String, Object?> written) =>
    switch (_text(written, 'kind')) {
      'place' => SearchPlacePayload(
        point: _numbers(written['point'], '`point`'),
        bounds: _optionalNumbers(written, 'bounds'),
      ),
      'poi' => SearchPoiPayload(
        point: _numbers(written['point'], '`point`'),
        category: switch (_optionalText(written, 'category')) {
          final String category => data_schema.POICategory(category),
          null => null,
        },
      ),
      'way' => SearchWayPayload(
        anchor: _numbers(written['anchor'], '`anchor`'),
        bounds: _optionalNumbers(written, 'bounds'),
        coordinates: written['coordinates'] == null
            ? null
            : [
                for (final position in _list(written, 'coordinates'))
                  _numbers(position, 'a position'),
              ],
      ),
      'itinerary' => SearchItineraryPayload(
        itineraryId: _text(written, 'itineraryId'),
        bounds: _optionalNumbers(written, 'bounds'),
        start: _optionalNumbers(written, 'start'),
      ),
      'zone' => SearchZonePayload(
        zoneId: _text(written, 'zoneId'),
        point: _optionalNumbers(written, 'point'),
        bounds: _optionalNumbers(written, 'bounds'),
      ),
      'collection' => SearchCollectionPayload(
        collectionId: _text(written, 'collectionId'),
        name: _optionalText(written, 'name'),
        description: _optionalText(written, 'description'),
        isPrivate: switch (written['isPrivate']) {
          final bool value => value,
          _ => null,
        },
      ),
      final kind => fail('`$kind` is no kind of payload'),
    };

Map<String, Object?> _pickCamera(SearchPickCamera camera) => switch (camera) {
  SearchPickFit(:final bounds) => {'bounds': bounds, 'kind': 'fit'},
  SearchPickFly(:final center, :final zoom) => {
    'center': center,
    'kind': 'fly',
    'zoom': zoom,
  },
  _ => fail('`$camera` is no camera move the fixture writes'),
};

Map<String, Object?> _mark(SearchHighlight mark) => switch (mark) {
  SearchPlaceHighlight(:final point) => {'kind': 'place', 'point': point},
  SearchPoiHighlight(:final point, :final category) => {
    'category': ?category,
    'kind': 'poi',
    'point': point,
  },
  SearchWayHighlight(:final anchor, :final bounds, :final coordinates) => {
    'anchor': anchor,
    'bounds': ?bounds,
    'coordinates': ?coordinates,
    'kind': 'way',
  },
  _ => fail('`$mark` is no mark the fixture writes'),
};

void main() {
  conformance('geo.search.highlight', (c) {
    final input = c.inputMap;
    expectAgrees([
      for (final part in highlightParts(
        _text(input, 'title'),
        _text(input, 'query'),
      ))
        {'match': part.match, 'text': part.text},
    ], c.expect);
  });

  conformance('geo.search.query', (c) {
    _holdConstant(c, 'searchLimitMax', searchLimitMax);
    final input = c.inputMap;
    final cap = input['limit'];
    final limit = switch (cap) {
      null => null,
      final int value => SearchLimit.of(value),
      final double value when value == value.truncateToDouble() =>
        SearchLimit.of(value.toInt()),
      _ => null,
    };
    if (cap != null && limit == null) {
      expectAgrees({'refused': true, 'rounds': <Object?>[]}, c.expect);
      return;
    }
    final played = fakeAsync((async) {
      final transport = _Transport();
      final engine = SearchEngine(
        configuration: SearchConfiguration(
          fetch: transport.fetch,
          limit: limit,
          targets: const [data_schema.SearchTarget.places],
        ),
      );
      for (final typed in _texts(input, 'queries')) {
        engine.setQuery(typed);
        async.elapse(searchTypingPause);
      }
      engine.close();
      transport.release();
      async.flushMicrotasks();
      return [for (final held in transport.sent) held.input];
    });
    expectAgrees({
      'refused': false,
      'rounds': [
        for (final input in played)
          {'limit': input.limit, 'query': input.query},
      ],
    }, c.expect);
  });

  conformance('geo.search.viewport-bounds', (c) {
    _holdConstant(c, 'cosineFloor', searchBoundsCosineFloor);
    _holdConstant(c, 'maxSpanDegrees', searchBoundsMaxSpanDegrees);
    final input = c.inputMap;
    expectAgrees(
      searchViewportBounds(
        _numbers(input['center'], '`center`'),
        _number(input, 'zoom'),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.search.rows', (c) {
    final input = c.inputMap;
    final entity = input['entity'];
    final query = _text(input, 'query');
    final row = switch (_text(input, 'kind')) {
      'place' => placeRow(data_schema.Place.fromJson(entity), query),
      'poi' => poiRow(data_schema.POI.fromJson(entity), query),
      'way' => wayRow(data_schema.Way.fromJson(entity), query),
      'itinerary' => itineraryRow(
        data_schema.ItinerarySearchResult.fromJson(entity),
        query,
      ),
      'collection' => collectionRow(
        data_schema.CollectionSearchResult.fromJson(entity),
        query,
      ),
      'zone' => zoneRow(data_schema.ZoneSearchResult.fromJson(entity), query),
      final kind => fail('`$kind` is no kind of row'),
    };
    expectAgrees(row == null ? null : _row(row), c.expect);
  });

  conformance('geo.search.filters', (c) {
    final input = c.inputMap;
    final filter = SearchFilter.values.firstWhere(
      (filter) => filter.id == _text(input, 'filter'),
      orElse: () => fail('`${input['filter']}` is no filter'),
    );
    expectAgrees([
      for (final section in sectionsForFilter([
        for (final name in _texts(input, 'sections')) _branch(name),
      ], filter))
        _branchName(section),
    ], c.expect);
  });

  conformance('geo.search.section-order', (c) {
    _holdConstant(c, 'sectionOrder', [
      for (final branch in searchSectionOrder) _branchName(branch),
    ]);
    _holdConstant(c, 'filters', [
      for (final filter in SearchFilter.values) filter.id,
    ]);
    expectAgrees(_playedScript(c), c.expect);
  });

  conformance('geo.search.typing-pause', (c) {
    _holdConstant(c, 'typingPauseMs', searchTypingPause.inMilliseconds);
    expectAgrees(_playedScript(c), c.expect);
  });

  conformance('geo.search.live-round', (c) {
    expectAgrees(_playedScript(c), c.expect);
  });

  conformance('geo.search.broaden', (c) {
    expectAgrees(_playedScript(c), c.expect);
  });

  conformance('geo.search.viewport-refresh', (c) {
    _holdConstant(
      c,
      'viewportRefreshMs',
      searchViewportRefreshPause.inMilliseconds,
    );
    expectAgrees(_playedScript(c), c.expect);
  });

  conformance('geo.search.focus', (c) {
    final input = c.inputMap;
    final played = _play({
      'camera': input['camera'],
      'pause': 0,
      'query': 'chamonix',
      'scoped': _flag(input, 'scoped'),
      'targets': ['places'],
    });
    if (played.requests.length != 1) {
      fail('a round of one branch sent ${played.requests.length}');
    }
    final sent = played.requests.first;
    expectAgrees({'bbox': sent.bbox, 'focus': sent.focus}, c.expect);
  });

  conformance('geo.search.list-state', (c) {
    final input = c.inputMap;
    final filter = SearchFilter.values.firstWhere(
      (filter) => filter.id == _text(input, 'filter'),
      orElse: () => fail('`${input['filter']}` is no filter'),
    );
    final written = _object(input['snapshot'], '`snapshot`');
    final sections = [
      for (final item in _list(written, 'sections'))
        () {
          final section = _object(item, 'a section');
          final branch = _branch(_text(section, 'id'));
          final state = switch (_text(section, 'state')) {
            'loading' => SearchSectionState.loading,
            'settled' => SearchSectionState.settled,
            'error' => SearchSectionState.failed(SearchBranchException(branch)),
            final other => fail('`$other` is no state of a section'),
          };
          return SearchSection(
            id: branch,
            state: state,
            rows: [
              for (final (index, title) in _texts(section, 'rows').indexed)
                SearchRow(
                  id: '$branch:$index',
                  title: title,
                  payload: SearchItineraryPayload(
                    itineraryId: '$branch-$index',
                  ),
                ),
            ],
          );
        }(),
    ];
    final shown = searchListState(
      SearchSnapshot(
        query: 'chamonix',
        isSearching: _flag(written, 'searching'),
        isSettled: _flag(written, 'settled'),
        hasFallenBack: _flag(written, 'fallback'),
        sections: sections,
      ),
      filter,
    );
    expectAgrees({
      'failed': [for (final section in shown.failed) _branchName(section.id)],
      'fallbackNote': shown.hasFallbackNote,
      'nothingFound': shown.isNothingFound,
      'rows': [for (final row in shown.rows) row.title],
      'status': switch (shown.status) {
        null => null,
        SearchListStatus(:final key, count: final count?) => {
          'count': count,
          'key': key,
        },
        SearchListStatus(:final key) => {'key': key},
      },
    }, c.expect);
  });

  conformance('geo.search.describe', (c) {
    final floor = _number(
      c.fixture.constants ?? fail('the fixture states no constants'),
      'elevationFloorMeters',
    );
    // The floor and the separator are read back through the line itself: an
    // elevation at the floor stated and one just under it, and the text
    // between two tokens.
    expect(describePoi(_hut(floor, 2000)), '${floor.round()} m');
    expect(describePoi(_hut(floor - 1, 2000)), '2.0 km');
    final separated = describeWay(
      data_schema.Way.fromJson({
        'highway': 'path',
        'name': 'X',
        'osm': {'id': '1', 'type': 'NODE'},
        'point': [6.85, 45.85],
        'region': 'Valais',
      }),
    );
    _holdConstant(
      c,
      'separator',
      separated.substring('Path'.length, separated.length - 'Valais'.length),
    );
    final input = c.inputMap;
    final entity = input['entity'];
    final wording = _wording(input['wording']);
    expectAgrees(switch (_text(input, 'kind')) {
      'place' => describePlace(
        data_schema.Place.fromJson(entity),
        wording: wording,
      ),
      'poi' => describePoi(data_schema.POI.fromJson(entity), wording: wording),
      'way' => describeWay(data_schema.Way.fromJson(entity), wording: wording),
      final kind => fail('`$kind` is no kind of result a line describes'),
    }, c.expect);
  });

  conformance('geo.search.pick', (c) {
    _holdConstant(c, 'pointZoom', pointZoom);
    final pick = pickTarget(
      _pickedPayload(_object(c.inputMap['payload'], '`payload`')),
    );
    expectAgrees({
      'camera': switch (pick.camera) {
        final camera? => _pickCamera(camera),
        null => null,
      },
      'mark': switch (pick.mark) {
        final mark? => _mark(mark),
        null => null,
      },
    }, c.expect);
  });
}
