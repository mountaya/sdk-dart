/// What the map runners share: the client a map draws through, the HTTP
/// exchanges the fixtures script, and the readers and writers that turn a
/// fixture's JSON into the engine's values and back.
///
/// Every value goes through the published libraries alone, so an `api: true`
/// runner may import it.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// A client for a map, sending through [httpClient], an exchange that
/// answers nothing at all unless one is given, repeating nothing, with a
/// session token so a Data API read is sent.
Mountaya mapClient({http.Client? httpClient, BaseUrls? baseUrls}) => Mountaya(
  credential: Credential.publishable(
    key: 'pk_test_abc',
    sessionToken: const SessionToken.value('sess_abc'),
  ),
  baseUrls: baseUrls,
  retry: const RetryPolicy(maxRetries: 0),
  httpClient:
      httpClient ??
      MockClient((request) async => throw http.ClientException('no answer')),
);

/// The contract's spelling of what [error] refuses as: a map engine's
/// refusal by its kind, and a call withdrawn as `cancelled`.
String refusalOf(Object error) => switch (error) {
  MapException(:final kind) => kind.id,
  AbortedException() => 'cancelled',
  _ => throw StateError('no map refusal: $error'),
};

/// The body an API answers [data] with, `{"data": ...}`.
String envelope(Object? data) => jsonEncode({'data': data});

/// A response of [status] carrying [body], JSON.
http.StreamedResponse jsonResponse(int status, String body) =>
    http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      status,
      headers: const {'content-type': 'application/json'},
    );

/// An error envelope of [status].
String errorBody(String code) => jsonEncode({
  'errors': [
    {'code': code, 'message': 'refused'},
  ],
});

/// The answer the Data API gives a query sent without its document, as the
/// persisted-query protocol has it ask for the document first.
const String persistedQueryMiss =
    '{"errors":[{"message":"PersistedQueryNotFound",'
    '"extensions":{"code":"PERSISTED_QUERY_NOT_FOUND"}}]}';

/// Whether [request] is a Data API query sent without its document.
bool isPersistedProbe(http.BaseRequest request) {
  if (request is! http.Request) return false;
  if (request.url.host != BaseUrls.standard.data.host) return false;
  final body = request.body;
  if (body.isEmpty) return request.url.queryParameters['query'] == null;
  final decoded = jsonDecode(body);
  return decoded is Map<String, Object?> && decoded['query'] == null;
}

/// The variables a Data API query sent, its `input` read.
Map<String, Object?> dataInputOf(http.BaseRequest request) {
  if (request is! http.Request) return const {};
  final decoded = jsonDecode(request.body);
  if (decoded is! Map<String, Object?>) return const {};
  final variables = decoded['variables'];
  if (variables is! Map<String, Object?>) return const {};
  final input = variables['input'];
  return input is Map<String, Object?> ? input : const {};
}

/// The Data API document a query sent, or the empty text.
String dataDocumentOf(http.BaseRequest request) {
  if (request is! http.Request) return '';
  final decoded = jsonDecode(request.body);
  if (decoded is! Map<String, Object?>) return '';
  final query = decoded['query'];
  return query is String ? query : '';
}

/// An exchange that answers every request at once with what [answer] gives
/// for it, a Data API query's probe answered as a persisted-query miss, and
/// records each one.
final class Serving extends http.BaseClient {
  /// An exchange answering through [answer].
  Serving(this.answer);

  /// The status and body each request is answered with.
  final (int, String) Function(http.BaseRequest request) answer;

  /// Every request sent, in order, a Data API probe left out.
  final List<http.BaseRequest> sent = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final read = await _readable(request);
    if (isPersistedProbe(read)) return jsonResponse(200, persistedQueryMiss);
    sent.add(read);
    final (status, body) = answer(read);
    return jsonResponse(status, body);
  }
}

/// One request a [Held] exchange holds, and the answer it waits on.
final class HeldRead {
  HeldRead._(this.request);

  /// The request sent.
  final http.BaseRequest request;

  final Completer<http.StreamedResponse> _answer =
      Completer<http.StreamedResponse>();

  /// Whether the request was cancelled before it was answered.
  bool cancelled = false;

  /// Whether the read waits on an answer.
  bool get isHeld => !_answer.isCompleted && !cancelled;
}

/// An exchange that holds every request until a step answers it, in the order
/// the requests were sent, and fails one as aborted the moment its call aborts
/// it, which it records.
///
/// A Data API query's probe is answered at once as a persisted-query miss and
/// is no read.
final class Held extends http.BaseClient {
  /// Every request sent, in order.
  final List<HeldRead> reads = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final read = await _readable(request);
    if (isPersistedProbe(read)) return jsonResponse(200, persistedQueryMiss);
    final held = HeldRead._(read);
    reads.add(held);
    if (request case http.Abortable(:final abortTrigger?)) {
      unawaited(
        abortTrigger.then((_) {
          if (held._answer.isCompleted) return;
          held.cancelled = true;
          held._answer.completeError(http.RequestAbortedException(request.url));
        }),
      );
    }
    return held._answer.future;
  }

  /// Lets the read [index] answer [body] with [status].
  void answer(int index, String body, {int status = 200}) {
    _settle(index).complete(jsonResponse(status, body));
  }

  /// Lets the read [index] answer [bytes], an image's, with a 200.
  void answerBytes(int index, List<int> bytes) {
    _settle(index).complete(
      http.StreamedResponse(
        Stream.value(bytes),
        200,
        headers: const {'content-type': 'image/png'},
      ),
    );
  }

  /// Lets the read [index] answer a 404, which no attempt repeats.
  void refuse(int index) {
    answer(index, errorBody('NOT_FOUND'), status: 404);
  }

  /// Fails every read still held, as a script ends, so no read waits for
  /// ever.
  void release() {
    for (var index = 0; index < reads.length; index += 1) {
      if (reads[index].isHeld) refuse(index);
    }
  }

  Completer<http.StreamedResponse> _settle(int index) {
    if (index < 0 || index >= reads.length || !reads[index].isHeld) {
      fail('read $index was never sent, or answered already');
    }
    return reads[index]._answer;
  }
}

/// [request] with its body read, so an answer can be chosen by it.
Future<http.BaseRequest> _readable(http.BaseRequest request) async {
  if (request is http.Request) return request;
  final bytes = await request.finalize().toBytes();
  return http.Request(request.method, request.url)
    ..headers.addAll(request.headers)
    ..bodyBytes = bytes;
}

/// One vector source's specification of the [layers] a case names, as the
/// Tile API answers one: each with its `id`, its `key`, its id where the case
/// names none, its `source_layer` and its `type`, at every zoom.
Map<String, Object?> specificationJson(
  String name,
  List<Object?> layers, {
  List<double>? bbox,
}) => {
  'bbox': ?bbox,
  'sources': [
    {
      'id': name,
      'layers': [
        for (final written in layers)
          () {
            final layer = objectOf(written);
            final id = textOf(layer['id']);
            return {
              'id': id,
              'key': layer['key'] ?? id,
              'layout': null,
              'paint': null,
              'source_layer': textOf(layer['source_layer']),
              'type': textOf(layer['type']),
              'zoom_max': 22,
              'zoom_min': 0,
            };
          }(),
      ],
      'tiles': ['https://tiles.test/$name/{z}/{x}/{y}'],
      'type': 'vector',
      'zoom_max': 22,
      'zoom_min': 0,
    },
  ],
};

/// An overlay of the layers catalogue drawing one source of one fill layer
/// named after its [slug], at every zoom, from [tiles] where they are given,
/// its time resolved by the [server] or the [client] where either is said
/// to resolve it.
Map<String, Object?> overlayJson(
  String slug, {
  List<String>? tiles,
  bool server = false,
  bool client = false,
}) => {
  'capabilities': {
    'client': {'timestamp': client},
    'server': {'timestamp': server},
  },
  'content_type': 'application/x-protobuf',
  'id': slug,
  'locales': <String, Object?>{},
  'slug': slug,
  'sources': [
    {
      'id': '$slug-source',
      'layers': [
        {
          'id': '$slug-layer',
          'key': slug,
          'layout': null,
          'paint': null,
          'source_layer': slug,
          'type': 'fill',
          'zoom_max': 22,
          'zoom_min': 0,
        },
      ],
      'tiles': tiles ?? ['https://tiles.test/$slug/{z}/{x}/{y}'],
      'type': 'vector',
      'zoom_max': 22,
      'zoom_min': 0,
    },
  ],
};

/// A terrain of the layers catalogue, by its [slug] and the address of each
/// variant's style.
Map<String, Object?> terrainJson(String slug, String light, String dark) => {
  'id': slug,
  'slug': slug,
  'locales': <String, Object?>{},
  'variants': {
    'light': {
      'style': {'url': light},
      'tiles': {
        'size': 512,
        'url': 'https://tiles.test/$slug/light/tiles.json',
      },
    },
    'dark': {
      'style': {'url': dark},
      'tiles': {'size': 512, 'url': 'https://tiles.test/$slug/dark/tiles.json'},
    },
  },
};

/// The layers catalogue holding [terrains] and the [classic] and
/// [enrichment] overlays given, its elevation named [mark], which tells one
/// read's catalogue from another's.
Map<String, Object?> catalogueJson({
  String mark = 'elevation',
  List<Object?> terrains = const [],
  List<String> classic = const [],
  List<String> enrichment = const [],
}) {
  final empty = {
    'capabilities': {
      'client': {'timestamp': false},
      'server': {'timestamp': false},
    },
    'content_type': 'application/x-protobuf',
    'id': 'none',
    'locales': <String, Object?>{},
    'slug': 'none',
    'sources': <Object?>[],
  };
  return {
    'elevation': {
      'id': mark,
      'tile_size': 512,
      'url': 'https://tiles.test/elevation.json',
    },
    'itineraries': empty,
    'zones': empty,
    'overlays': [
      {
        'children': [for (final slug in classic) overlayJson(slug)],
        'id': 'classic',
        'locales': <String, Object?>{},
        'slug': 'conditions',
      },
      {
        'children': [for (final slug in enrichment) overlayJson(slug)],
        'id': 'stacked',
        'locales': <String, Object?>{},
        'slug': 'enrichment',
      },
    ],
    'terrains': terrains,
  };
}

/// [value] as an object, failing the case where it is none.
Map<String, Object?> objectOf(Object? value) {
  if (value is Map<String, Object?>) return value;
  fail('$value is not an object');
}

/// [value] as an array, failing the case where it is none.
List<Object?> listOf(Object? value) {
  if (value is List<Object?>) return value;
  fail('$value is not an array');
}

/// [value] as a text, failing the case where it is none.
String textOf(Object? value) {
  if (value is String) return value;
  fail('$value is not a text');
}

/// [value] as a number, failing the case where it is none.
double numberOf(Object? value) {
  if (value is num) return value.toDouble();
  fail('$value is not a number');
}

/// [value] as a boolean, failing the case where it is none.
bool boolOf(Object? value) {
  if (value is bool) return value;
  fail('$value is not a boolean');
}

/// [value] as a list of numbers, or `null` where it is no array of numbers,
/// a value no `List<double>` holds.
List<double>? numbersOrNull(Object? value) {
  if (value is! List<Object?>) return null;
  final numbers = <double>[];
  for (final item in value) {
    if (item is! num) return null;
    numbers.add(item.toDouble());
  }
  return numbers;
}

/// [value] as a list of numbers, failing the case where it is none.
List<double> numbersOf(Object? value) =>
    numbersOrNull(value) ?? fail('$value is not an array of numbers');

/// [value] as a list of texts, failing the case where it is none.
List<String> textsOf(Object? value) => [
  for (final item in listOf(value)) textOf(item),
];

/// A camera, `{ bearing, center, pitch, zoom }`.
Map<String, Object?> cameraJson(CameraPose pose) => {
  'bearing': pose.bearing,
  'center': pose.center,
  'pitch': pose.pitch,
  'zoom': pose.zoom,
};

/// The members a camera move states, and no other.
Map<String, Object?> targetJson(CameraTarget target) => {
  'bearing': ?target.bearing,
  'center': ?target.center,
  'pitch': ?target.pitch,
  'zoom': ?target.zoom,
};

/// A zoom window as the fixtures write one, `{ max, min }`.
Map<String, Object?> windowJson(ZoomBounds window) => {
  'max': window.maxZoom,
  'min': window.minZoom,
};

/// A drawing call's `fit` as written, read as a Dart caller hands it: absent or
/// `false` is none, `true` a fit stating nothing, options a fit of the members
/// they state, each of [unstated] left `null`.
///
/// A fit that is neither a boolean nor options is refused as `kind-mismatch`,
/// and a member no `CameraFit` holds, text or a duration that is no number, as
/// `number-refused`; an endless duration is the longest `Duration`, refused by
/// no type, which the engine reads.
({CameraFit? fit, String? refused}) readFit(
  Map<String, Object?> input,
  Set<String> unstated,
) {
  if (!input.containsKey('fit')) return (fit: null, refused: null);
  final written = input['fit'];
  if (written is bool) {
    return (fit: written ? const CameraFit() : null, refused: null);
  }
  if (written is! Map<String, Object?>) {
    return (fit: null, refused: 'kind-mismatch');
  }
  PixelPadding? padding;
  double? maxZoom;
  Duration? duration;
  final writtenPadding = written['padding'];
  if (written.containsKey('padding') && !unstated.contains('padding')) {
    switch (writtenPadding) {
      case num():
        padding = PixelPadding.all(writtenPadding.toDouble());
      case Map<String, Object?>():
        final edges = [
          for (final edge in ['top', 'right', 'bottom', 'left'])
            writtenPadding[edge],
        ];
        if (edges.any((edge) => edge is! num)) {
          return (fit: null, refused: 'number-refused');
        }
        final [top, right, bottom, left] = [
          for (final edge in edges) (edge as num).toDouble(),
        ];
        padding = PixelPadding(
          top: top,
          right: right,
          bottom: bottom,
          left: left,
        );
      default:
        return (fit: null, refused: 'number-refused');
    }
  }
  if (written.containsKey('maxZoom') && !unstated.contains('maxZoom')) {
    final ceiling = written['maxZoom'];
    if (ceiling is! num) return (fit: null, refused: 'number-refused');
    maxZoom = ceiling.toDouble();
  }
  if (written.containsKey('duration') && !unstated.contains('duration')) {
    final milliseconds = written['duration'];
    if (milliseconds is! num || milliseconds.isNaN) {
      return (fit: null, refused: 'number-refused');
    }
    if (milliseconds.isInfinite) {
      return (fit: null, refused: 'number-refused');
    }
    duration = Duration(microseconds: (milliseconds * 1000).round());
  }
  return (
    fit: CameraFit(padding: padding, maxZoom: maxZoom, duration: duration),
    refused: null,
  );
}

/// The members a fit states: its padding as one number where the case wrote
/// one, else per edge, its duration in milliseconds.
Map<String, Object?> fitOptionsJson(
  CameraFit fit, {
  required bool paddingAsOne,
}) {
  final padding = fit.padding;
  return {
    if (fit.duration case final duration?)
      'duration': duration.inMicroseconds / 1000,
    'maxZoom': ?fit.maxZoom,
    if (padding != null)
      'padding': paddingAsOne
          ? padding.top
          : {
              'bottom': padding.bottom,
              'left': padding.left,
              'right': padding.right,
              'top': padding.top,
            },
  };
}

/// A feature a renderer found, as the fixtures write one, built through
/// `QueriedFeature`'s published constructor.
QueriedFeature featureOf(Object? written) {
  final fields = objectOf(written);
  final properties = fields['properties'];
  return QueriedFeature(
    properties: properties == null ? const {} : objectOf(properties),
    geometry: GeoJsonGeometry.fromJson(fields['geometry']),
    layer: textOf(fields['layer']),
    sourceLayer: fields['sourceLayer'] as String?,
    id: fields['id'],
  );
}

/// The features a renderer found under [key] of [input], topmost first,
/// none where it states none.
List<QueriedFeature> featuresOf(Map<String, Object?> input, String key) => [
  if (input[key] != null)
    for (final written in listOf(input[key])) featureOf(written),
];

/// A feature a query answers, as the fixtures expect one: a GeoJSON feature,
/// with its id where it has one, its layer and its source layer where it has
/// one.
Map<String, Object?> featureJson(QueriedFeature feature) => feature.toJson();

/// Places each layer [input] names under `placed` at its rank, as a map
/// places its own.
void placeLayers(Map<String, Object?> input, MapEngine map) {
  for (final written in listOf(input['placed'] ?? const <Object?>[])) {
    final layer = objectOf(written);
    map.addLayer(
      MapLayer(
        id: textOf(layer['id']),
        type: tile_schema.TileLayerType.line,
        source: 'placed',
        rank: numberOf(layer['rank']).toInt(),
      ),
    );
  }
}

/// A tap or a long press as the fixtures expect the event, `{ event, lngLat,
/// point }`.
Map<String, Object?> gestureJson(String name, MapTap tap) => {
  'event': name,
  'lngLat': tap.position,
  'point': tap.point,
};

/// Every event [map] tells while [play] runs, in order, read by a listener
/// that begins before it, the stream's deliveries flushed after.
Future<List<MapEvent>> told(
  MapEngine map,
  FutureOr<void> Function() play,
) async {
  final events = <MapEvent>[];
  final listening = map.events().listen(events.add);
  await play();
  await pumpEventQueue();
  await listening.cancel();
  return events;
}

/// A geolocation answering one fix, which records whether it was asked.
final class OneFix implements Geolocation {
  /// A geolocation answering [answer].
  OneFix(this.answer);

  /// What it answers.
  final GeolocationFix answer;

  /// Whether it was asked for a fix.
  bool asked = false;

  @override
  Future<GeolocationFix> locate() async {
    asked = true;
    return answer;
  }

  @override
  Future<GeolocationPermission> permission() async =>
      GeolocationPermission.granted;
}
