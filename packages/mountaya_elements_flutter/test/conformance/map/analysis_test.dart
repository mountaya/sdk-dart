/// How a map holds, edits and asks for the Data API results it draws, run
/// through the published libraries alone.
library;

import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.analysis.slots', (c) async {
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final ids = <(String, String)>[];
    final answers = <Object?>[];
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      switch (textOf(step['step'])) {
        case 'add':
          final id = await _add(textOf(step['kind']), step['result'], map);
          // A step stating no name names the result by the id it is drawn
          // under.
          ids.add((_nameOrNone(step) ?? id, id));
        case 'pois':
          await map.setPointsOfInterestResult(
            data_schema.PoisResult.fromJson(step['result']),
          );
          ids
            ..removeWhere((held) => held.$2 == MapEngine.poisAnalysisId)
            ..add((
              _nameOrNone(step) ?? MapEngine.poisAnalysisId,
              MapEngine.poisAnalysisId,
            ));
        case 'remove':
          // A removal names the result by the name it was added under, or by
          // the id it is drawn under.
          map.removeAnalysis(switch (step['id']) {
            final String id => id,
            _ => _idOf(ids, textOf(step['name'])),
          });
        case 'clear':
          _clear(textOf(step['kind']), map);
        case final other:
          fail('no step is called `$other`');
      }
      answers.add(
        _drawn(ids, map, (feature) => feature.properties[featureIndexProperty]),
      );
    }
    map.close();
    expectAgrees(answers, c.expect);
  });

  conformance('map.analysis.edit', (c) async {
    final exchange = _Queries(holding: false);
    final map = MapEngine(
      mapClient(httpClient: exchange),
      geolocation: const InertGeolocation(),
    );
    final ids = <(String, String)>[];
    final refused = <Object?>[];
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      try {
        switch (textOf(step['step'])) {
          case 'add':
            final kind = textOf(step['kind']);
            final input = step['input'];
            ids.add((
              textOf(step['name']),
              input != null
                  ? await _ask(kind, input, map)
                  : await _add(kind, step['result'], map),
            ));
          case 'edit':
            final unstated = textsOf(step['unstated'] ?? const <Object?>[]);
            final stated = {
              for (final MapEntry(:key, :value) in objectOf(
                step['patch'] ?? const <String, Object?>{},
              ).entries)
                if (!unstated.contains(key)) key: value,
            };
            final options = step['options'];
            await _edit(
              textOf(step['kind']),
              _idOf(ids, textOf(step['name'])),
              stated,
              options == null ? null : objectOf(options),
              map,
            );
          case final other:
            fail('no step is called `$other`');
        }
        refused.add(null);
      } on MapException catch (error) {
        refused.add(error.kind.id);
      }
    }
    final drawn = _marks(ids, map);
    map.close();
    expectAgrees({
      'drawn': drawn,
      'queries': [for (final query in exchange.queries) query.written],
      'refused': refused,
    }, c.expect);
  });

  conformance('map.analysis.requests', (c) {
    // The script is played on a virtual clock over a client holding every
    // query until a step answers it, each step settled before the next.
    fakeAsync((async) {
      final exchange = _Queries(holding: true);
      final map = MapEngine(
        mapClient(httpClient: exchange),
        geolocation: const InertGeolocation(),
      );
      final calls = <String>[];
      final ids = <(String, String)>[];
      void track(Future<void> Function() call) {
        final index = calls.length;
        calls.add('waiting');
        unawaited(
          call().then<void>(
            (_) => calls[index] = 'answered',
            onError: (Object error) => calls[index] =
                error is MapException &&
                    error.kind == MapExceptionKind.cancelled
                ? 'cancelled'
                : 'failed',
          ),
        );
      }

      for (final written in listOf(c.inputMap['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'add':
            final added = textOf(step['name']);
            final input = data_schema.IsochronesInput.fromJson(step['input']);
            track(() async {
              final handle = await map.addIsochrones(input);
              ids.add((added, handle.id));
            });
          case 'edit':
            final stated = objectOf(step['patch'] ?? const <String, Object?>{});
            final id = _idOf(ids, textOf(step['name']));
            track(
              () => map.editIsochrones(
                id,
                patch: stated.isEmpty
                    ? null
                    : (input) => data_schema.IsochronesInput.fromJson({
                        ...input.toJson(),
                        ...stated,
                      }),
              ),
            );
          case 'answer':
            exchange.answer(numberOf(step['query']).toInt());
          case 'remove':
            map.removeAnalysis(_idOf(ids, textOf(step['name'])));
          case 'clear':
            _clear(textOf(step['kind']), map);
          case final other:
            fail('no step is called `$other`');
        }
        async.flushMicrotasks();
      }
      final outcomes = [...calls];
      final sent = [
        for (final query in exchange.queries)
          {'input': query.input, 'kind': 'isochrones'},
      ];
      final cancelled = [
        for (var index = 0; index < exchange.queries.length; index += 1)
          if (exchange.queries[index].cancelled) index,
      ];
      final drawn = _marks(ids, map);
      exchange.release();
      async.flushMicrotasks();
      map.close();
      expectAgrees({
        'calls': outcomes,
        'cancelled': cancelled,
        'drawn': drawn,
        'sent': sent,
      }, c.expect);
    });
  });
}

/// The name [step] adds its result under, or `null` where it states none.
String? _nameOrNone(Map<String, Object?> step) => switch (step['name']) {
  null => null,
  final Object name => textOf(name),
};

/// The id the result added under [name] was drawn under last, or an id
/// nothing is drawn under.
String _idOf(List<(String, String)> ids, String name) {
  for (final (added, id) in ids.reversed) {
    if (added == name) return id;
  }
  return 'analysis:none:0';
}

/// Draws [result], a result of [kind] handed over, and answers its id.
Future<String> _add(String kind, Object? result, MapEngine map) async =>
    switch (kind) {
      'directions' => (await map.addDirectionsResult(
        data_schema.DirectionsResult.fromJson(result),
      )).id,
      'suggestions' => (await map.addSuggestionsResult(
        data_schema.SuggestionsResult.fromJson(result),
      )).id,
      'isochrones' => (await map.addIsochronesResult(
        data_schema.IsochronesResult.fromJson(result),
      )).id,
      'places' => (await map.addPlacesResult(
        data_schema.GeocodeResult.fromJson(result),
      )).id,
      _ => fail('no result of kind `$kind` is drawn as handed over'),
    };

/// Asks for a result of [kind] with [input], and answers its id.
Future<String> _ask(String kind, Object? input, MapEngine map) async =>
    switch (kind) {
      'isochrones' => (await map.addIsochrones(
        data_schema.IsochronesInput.fromJson(input),
      )).id,
      'suggestions' => (await map.addSuggestions(
        data_schema.SuggestionsInput.fromJson(input),
      )).id,
      'directions' => (await map.addDirections(
        data_schema.DirectionsInput.fromJson(input),
      )).id,
      _ => fail('no result of kind `$kind` is asked for'),
    };

/// Edits the result [id] through the edit of [kind], with the members
/// [stated] merged onto its input and the draw [options].
Future<void> _edit(
  String kind,
  String id,
  Map<String, Object?> stated,
  Map<String, Object?>? options,
  MapEngine map,
) async {
  final chosen = options?['chosen'];
  T Function(T)? patched<T>(
    Map<String, Object?> Function(T) write,
    T Function(Object?) read,
  ) => stated.isEmpty ? null : (input) => read({...write(input), ...stated});
  switch (kind) {
    case 'isochrones':
      await map.editIsochrones(
        id,
        patch: patched(
          (data_schema.IsochronesInput input) => input.toJson(),
          data_schema.IsochronesInput.fromJson,
        ),
      );
    case 'suggestions':
      await map.editSuggestions(
        id,
        patch: patched(
          (data_schema.SuggestionsInput input) => input.toJson(),
          data_schema.SuggestionsInput.fromJson,
        ),
        chosen: chosen is num ? chosen.toInt() : null,
      );
    case 'directions':
      await map.editDirections(
        id,
        patch: patched(
          (data_schema.DirectionsInput input) => input.toJson(),
          data_schema.DirectionsInput.fromJson,
        ),
      );
    default:
      fail('no result of kind `$kind` is edited');
  }
}

/// Clears every result of [kind].
void _clear(String kind, MapEngine map) {
  switch (kind) {
    case 'directions':
      map.clearDirections();
    case 'suggestions':
      map.clearSuggestions();
    case 'isochrones':
      map.clearIsochrones();
    case 'places':
      map.clearPlaces();
    case 'matrix':
      map.clearMatrix();
    case 'pois':
      map.clearPointsOfInterest();
    default:
      fail('no kind `$kind` is cleared');
  }
}

/// Each result [map] draws, by the name it was added under, with what
/// [write] reads of each feature its source draws.
Map<String, Object?> _drawn(
  List<(String, String)> ids,
  MapEngine map,
  Object? Function(GeoJsonFeature feature) write,
) => {
  for (final source in map.state.sources)
    _nameOf(ids, source.id): [
      for (final feature
          in (source.data ?? fail('`${source.id}` is no GeoJSON')).features)
        write(feature),
    ],
};

/// The name the result drawn from [sourceId] was added under.
String _nameOf(List<(String, String)> ids, String sourceId) {
  for (final (name, id) in ids.reversed) {
    if ('mountaya-$id' == sourceId) return name;
  }
  fail('the map draws `$sourceId`, which no step drew');
}

/// What each result draws: a suggestion's `chosen` and any other feature's
/// `value`.
Map<String, Object?> _marks(List<(String, String)> ids, MapEngine map) =>
    _drawn(
      ids,
      map,
      (feature) => feature.properties[featureKindProperty] == 'suggestion'
          ? feature.properties['chosen']
          : feature.properties['value'],
    );

/// One query a [_Queries] exchange was asked.
final class _Query {
  _Query(this.kind, this.input);

  final String kind;
  final Object? input;
  final Completer<http.StreamedResponse> answer =
      Completer<http.StreamedResponse>();
  bool cancelled = false;

  Map<String, Object?> get written => {'input': input, 'kind': kind};
}

/// A Data API exchange answering isochrones with a band per value of the
/// query's `range`, each band's value that value, suggestions with three
/// candidates and directions with one route, at once or, [holding], once a
/// step answers it, a query whose call aborts it failing at once.
final class _Queries extends http.BaseClient {
  _Queries({required this.holding});

  final bool holding;
  final List<_Query> queries = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final read = request is http.Request
        ? request
        : (http.Request(request.method, request.url)
            ..bodyBytes = await request.finalize().toBytes());
    if (isPersistedProbe(read)) return jsonResponse(200, persistedQueryMiss);
    final query = _Query(_kindOf(dataDocumentOf(read)), dataInputOf(read));
    queries.add(query);
    if (!holding) return jsonResponse(200, _answered(query));
    if (request case http.Abortable(:final abortTrigger?)) {
      unawaited(
        abortTrigger.then((_) {
          if (query.answer.isCompleted) return;
          query.cancelled = true;
          query.answer.completeError(http.RequestAbortedException(request.url));
        }),
      );
    }
    return query.answer.future;
  }

  void answer(int index) {
    if (index >= queries.length || queries[index].answer.isCompleted) return;
    final query = queries[index];
    query.answer.complete(jsonResponse(200, _answered(query)));
  }

  void release() {
    for (final query in queries) {
      if (!query.answer.isCompleted) {
        query.answer.complete(jsonResponse(503, errorBody('UNAVAILABLE')));
      }
    }
  }

  static String _kindOf(String document) {
    final words = document
        .split(RegExp('[^A-Za-z]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final index = words.indexOf('query');
    if (index < 0 || index + 1 >= words.length) return '';
    final operation = words[index + 1].toLowerCase();
    return operation == 'geocode' ? 'places' : operation;
  }

  static String _answered(_Query query) {
    Map<String, Object?> route(int seed) => {
      'distance': 1000,
      'duration': 600,
      'geometry': {
        'coordinates': [
          [6.86, 45.83],
          [6.9, 45.9],
        ],
        'type': 'LineString',
      },
      'summary': 'Route $seed',
    };
    final input = query.input;
    final fields = input is Map<String, Object?>
        ? input
        : const <String, Object?>{};
    final locations = fields['locations'];
    final center = locations is List<Object?> && locations.isNotEmpty
        ? locations.first
        : const [6.86, 45.83];
    switch (query.kind) {
      case 'isochrones':
        final range = fields['range'];
        return jsonEncode({
          'data': {
            'isochrones': {
              'isochrones': [
                for (final value in range is List<Object?> ? range : const [])
                  {
                    'area': 1,
                    'center': center,
                    'geometry': {
                      'coordinates': [
                        [
                          [6.85, 45.82],
                          [6.87, 45.82],
                          [6.87, 45.84],
                          [6.85, 45.82],
                        ],
                      ],
                      'type': 'Polygon',
                    },
                    'reachFactor': 1,
                    'value': value,
                  },
              ],
            },
          },
        });
      case 'suggestions':
        return jsonEncode({
          'data': {
            'suggestions': {
              'routes': [route(0), route(1), route(2)],
            },
          },
        });
      default:
        return jsonEncode({
          'data': {
            'directions': {
              'routes': [route(0)],
            },
          },
        });
    }
  }
}
