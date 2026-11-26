/// A renderer's request played through the live renderer on the host: the
/// `MapLibreSurface` a `MapView` draws through, over a MapLibre platform that
/// draws nowhere, and MapLibre's request hook whose native side the case
/// plays on its channel, answering as the platform would.
///
/// The engine runs on the scripted surface in the runners that state what the
/// renderer reports; this plays what the renderer itself decides as it hears
/// an answer: which credential a request left under, a style asked for again,
/// the waits of its own run out, and a read of the client's credential that
/// throws (`map.events.access-refused`). The native side is played on the
/// channel the plugin prints, so its codec is imported from the package's
/// own printed messages, and nothing else is reached past the public
/// libraries but the renderer and its hook, which `MapView` builds.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show AnnotationType, MapLibreMapController, MapLibrePlatform;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/map_libre_surface.dart';
import 'package:mountaya_elements_flutter/src/seams/engines/map_request_hook.dart';
import 'package:mountaya_elements_flutter/src/seams/pigeon/messages.g.dart';

/// The credential a request the case plays left under: the one the map
/// sends as the answer arrives, or one it no longer sends.
enum SentUnder {
  /// The headers the map's rules give now.
  current,

  /// Headers the map's rules gave before, no longer given.
  superseded,
}

/// Plays a failure of the request the live renderer makes for itself to [url]
/// through [client]: the request answered with [status], or reaching no answer
/// where it is `null`, under [sentUnder]; where [again] is stated, the style
/// asked for again once and answered so under [again].
///
/// The map's base map is [url] where it names a style document, none otherwise.
/// Every wait of the renderer's own is run out on a virtual clock before what
/// the map told is answered, in order.
///
/// An answer of 200 to 299, or 304, is one the native side reports for no
/// address but those of the map's own sources, so it is not played: what the
/// map tells of it is what its own waits tell. A request a rule of the map's
/// blocks is never sent, as the native side never sends it, and is heard as
/// one that reached no answer.
List<MapEvent> playThroughRenderer(
  Mountaya client, {
  required String url,
  required int? status,
  SentUnder sentUnder = SentUnder.current,
  SentUnder? again,
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  final told = <MapEvent>[];
  fakeAsync((async) {
    final native = _NativeHook()..install();
    final isStyle = Uri.parse(url).path.endsWith('/style.json');
    final map = MapEngine(
      client,
      style: isStyle ? Uri.parse(url) : null,
      geolocation: const InertGeolocation(),
    );
    final listening = map.events().listen(told.add);
    final surface = MapLibreSurface(map, hook: MapRequestHook())
      ..canvas = const Size(800, 600);
    surface.connect(
      MapLibreMapController(
        maplibrePlatform: _Platform(),
        annotationOrder: const [],
        annotationConsumeTapEvents: const [AnnotationType.symbol],
      ),
    );
    async.flushMicrotasks();
    // The empty style the map is built on loads, and the map's own is asked
    // for once the hook holds the rules.
    surface.styleLoaded();
    async.flushMicrotasks();
    void answer(SentUnder under) {
      final map = native.map ?? fail('the map handed the hook no rules');
      final current = native.credential ?? 0;
      // A request a rule of the map's blocks is never sent, and is heard as
      // one that reached no answer, whatever it would have met.
      final blocked = native.blocks(url);
      final heard = blocked ? null : status;
      if (heard != null && heard < 400) return;
      native.hear(
        url,
        heard,
        map: map,
        credential: under == SentUnder.current ? current : current - 1,
      );
      async.flushMicrotasks();
    }

    answer(sentUnder);
    if (again != null) answer(again);
    // The renderer's own waits, a style's deadline among them.
    async
      ..elapse(const Duration(minutes: 1))
      ..flushMicrotasks();
    surface.close();
    map.close();
    unawaited(listening.cancel());
    async.flushMicrotasks();
    native.uninstall();
  });
  return told;
}

/// The messenger the plugin's channels are played on.
TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The prefix of the request hook's host channels.
const String _host =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestHostApi';

/// The channel the request hook tells what it heard on.
const String _answered =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestFlutterApi.answered';

/// MapLibre's request hook as the plugin's native side holds it: it keeps
/// the number of the map that handed it rules last, of the credential those
/// rules give and the patterns of the rules that block, and tells what the
/// case says it heard.
final class _NativeHook {
  int? map;
  int? credential;
  List<String> _blocking = const [];

  /// Whether a rule of the map's blocks a request to [url], which the
  /// native side never sends.
  bool blocks(String url) =>
      _blocking.any((pattern) => RegExp(pattern).hasMatch(url));

  void install() {
    _handle('setRules', (message) {
      if (message case [
        final int map,
        final int credential,
        final List<Object?> rules,
        _,
      ]) {
        this.map = map;
        this.credential = credential;
        _blocking = [
          for (final rule in rules.cast<MapHeaderRuleMessage>())
            if (rule.blocks) rule.pattern,
        ];
      }
    });
    _handle('release', (_) {});
    _handle('releaseAll', (_) {});
  }

  void uninstall() {
    for (final method in ['setRules', 'release', 'releaseAll']) {
      _messenger.setMockMessageHandler('$_host.$method', null);
    }
  }

  void _handle(String method, void Function(Object? message) read) =>
      _messenger.setMockDecodedMessageHandler<Object?>(
        BasicMessageChannel<Object?>(
          '$_host.$method',
          MapRequestHostApi.pigeonChannelCodec,
        ),
        (message) async {
          read(message);
          return const <Object?>[];
        },
      );

  /// Tells the maps the hook heard an answer of [status] to [url], its
  /// request sent under the rules of the map numbered [map] giving the
  /// credential numbered [credential].
  void hear(
    String url,
    int? status, {
    required int map,
    required int credential,
  }) => unawaited(
    _messenger.handlePlatformMessage(
      _answered,
      MapRequestFlutterApi.pigeonChannelCodec.encodeMessage(<Object?>[
        [
          MapAnswerMessage(
            url: url,
            status: status,
            map: map,
            credential: credential,
          ),
        ],
      ]),
      (_) {},
    ),
  );
}

/// `maplibre_gl`'s platform for a map drawn nowhere: a style handed over
/// loads at once when the renderer is told so, and every other call is
/// answered with nothing.
final class _Platform extends MapLibrePlatform {
  @override
  Future<void> setStyle(String styleString) async {}

  @override
  Future<String?> getStyle() async => '{"version":8,"sources":{},"layers":[]}';

  @override
  Future<List<Object?>> getSourceIds() async => const <Object?>[];

  @override
  Future<List<dynamic>> queryRenderedFeatures(
    math.Point<double> point,
    List<String> layerIds,
    List<Object>? filter,
  ) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = '${invocation.memberName}'.replaceAll(
      RegExp(r'^Symbol\("|"\)$'),
      '',
    );
    return switch (name) {
      'moveCamera' || 'animateCamera' => Future<bool?>.value(true),
      'easeCamera' => Future<bool>.value(true),
      'querySourceFeatures' => Future<List<Object?>>.value(const []),
      _ => Future<void>.value(),
    };
  }
}
