/// The camera's capabilities, run through the published libraries alone, the
/// engine drawing on the scripted surface.
///
/// `map.camera.pose` proves readCameraTarget, `map.camera.fit-options`
/// readCameraFit, `map.camera.zoom-window` zoomWindowAfter and
/// `map.camera.control-moves` controlMoveTarget, each through `MapEngine`.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.camera.pose', (c) {
    final input = c.inputMap;
    final pose = objectOf(input['pose']);
    final unstated = textsOf(input['unstated'] ?? const <Object?>[]).toSet();
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    final target = _target(pose, unstated);
    String? refused = target.refused;
    if (target.target case final stated?) {
      try {
        switch (textOf(input['move'])) {
          case 'jump':
            map.jump(stated);
          case 'ease':
            map.ease(stated);
          case 'fly':
            map.fly(stated);
          case final other:
            fail('no move is called `$other`');
        }
      } on MapException catch (refusal) {
        refused = refusal.kind.id;
      }
    }
    if (refused != null && surface.moves.isNotEmpty) {
      fail('a refused move handed the renderer ${surface.moves}');
    }
    final handed = refused == null ? surface.moves.last.target : null;
    map.close();
    expectAgrees({
      'pose': handed == null ? null : targetJson(handed),
      'refused': refused,
    }, c.expect);
  });

  conformance('map.camera.fit-options', (c) async {
    final input = c.inputMap;
    final unstated = textsOf(input['unstated'] ?? const <Object?>[]).toSet();
    final read = readFit(input, unstated);
    if (read.refused case final kind?) {
      expectAgrees({'drawn': false, 'fit': null, 'refused': kind}, c.expect);
      return;
    }
    if (input.containsKey('bounds')) {
      expectAgrees(_framedBox(input, read.fit), c.expect);
      return;
    }
    final exchange = Serving(
      (request) => (
        200,
        envelope(
          specificationJson(
            'collection',
            const [
              {
                'id': 'collection-lines',
                'key': 'lines',
                'source_layer': 'itinerary_lines',
                'type': 'line',
              },
            ],
            bbox: const [6.8, 45.8, 6.95, 45.9],
          ),
        ),
      ),
    );
    final map = MapEngine(
      mapClient(httpClient: exchange),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map);
    final bool drawn;
    try {
      drawn = await map.setCollection('c', fit: read.fit);
    } on MapException catch (refused) {
      if (map.state.layers.isNotEmpty ||
          surface.frames.isNotEmpty ||
          exchange.sent.isNotEmpty) {
        fail('a refused fit read, drew or framed something');
      }
      expectAgrees({
        'drawn': false,
        'fit': null,
        'refused': refused.kind.id,
      }, c.expect);
      return;
    }
    if (surface.frames.length > 1) fail('the content was framed twice');
    final written = input['fit'];
    final paddingAsOne =
        written is Map<String, Object?> && written['padding'] is num;
    final framed = surface.frames.firstOrNull;
    expectAgrees({
      'drawn': drawn,
      'fit': framed == null
          ? null
          : fitOptionsJson(framed.fit, paddingAsOne: paddingAsOne),
      'refused': null,
    }, c.expect);
  });

  conformance('map.camera.zoom-window', (c) async {
    // MapLibre Native's limits are the engine's own, the window a map opens
    // with and the one a release goes back to.
    final native = MapEngine(
      mapClient(),
      geolocation: const InertGeolocation(),
    );
    final opened = native.state.zoomBounds;
    native
      ..setZoomBounds(
        min: const ZoomLimit.zoom(4),
        max: const ZoomLimit.zoom(6),
      )
      ..setZoomBounds(min: ZoomLimit.released, max: ZoomLimit.released);
    expect(native.state.zoomBounds, opened);
    native.close();
    expectAgrees(objectOf(c.fixture.constants?['maplibreNative']), {
      'ceiling': opened.maxZoom,
      'floor': opened.minZoom,
    });
    final input = c.inputMap;
    final renderer = ZoomBounds(
      minZoom: numberOf(input['floor']),
      maxZoom: numberOf(input['ceiling']),
    );
    final held = objectOf(input['held']);
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    ScriptedMapSurface(map, zoomLimits: renderer);
    map.setZoomBounds(
      min: ZoomLimit.zoom(numberOf(held['min'])),
      max: ZoomLimit.zoom(numberOf(held['max'])),
    );
    var reported = 0;
    final listening = map.subscribe().listen((_) => reported += 1);
    addTearDown(listening.cancel);
    var told = 0;
    final answers = <Object?>[];
    for (final written in listOf(input['calls'])) {
      final call = objectOf(written);
      final before = map.state;
      final min = _limit(call, 'min');
      final max = _limit(call, 'max');
      String? refused;
      if (min == null || max == null) {
        refused = 'number-refused';
      } else {
        try {
          map.setZoomBounds(min: min, max: max);
        } on MapException catch (refusal) {
          refused = refusal.kind.id;
        }
      }
      final moved = map.state != before;
      if (moved) told += 1;
      answers.add({
        'refused': refused,
        'told': moved,
        'window': windowJson(map.state.zoomBounds),
      });
    }
    await pumpEventQueue();
    map.close();
    expect(reported, told, reason: 'one state is told per call that moved');
    expectAgrees(answers, c.expect);
  });

  conformance('map.camera.control-moves', (c) {
    final input = c.inputMap;
    final camera = objectOf(input['camera']);
    final window = objectOf(input['window']);
    final map = MapEngine(
      mapClient(),
      camera: CameraPose(
        center: numbersOf(camera['center']),
        zoom: numberOf(camera['zoom']),
        pitch: numberOf(camera['pitch']),
        bearing: numberOf(camera['bearing']),
      ),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(
      map,
      zoomLimits: const ZoomBounds(minZoom: -2, maxZoom: 22),
    );
    map.setZoomBounds(
      min: ZoomLimit.zoom(numberOf(window['min'])),
      max: ZoomLimit.zoom(numberOf(window['max'])),
    );
    final Set<String> handed;
    switch (textOf(input['move'])) {
      case 'zoom-in':
        map.zoomIn();
        handed = {'zoom'};
      case 'zoom-out':
        map.zoomOut();
        handed = {'zoom'};
      case 'reset-north':
        map.resetNorth();
        handed = {'bearing', 'pitch'};
      case final other:
        fail('no control moves `$other`');
    }
    final moved = surface.moves.last.target;
    expect(targetJson(moved).keys.toSet(), handed);
    final after = map.state.camera;
    map.close();
    expectAgrees(cameraJson(after), c.expect);
  });

  conformance('map.camera.locate', (c) async {
    final constants = c.fixture.constants;
    expectAgrees(constants?['maxZoom'], locateMaxZoom);
    // The device's own geolocation answers a fix the device made within
    // `maxFixAgeMs` at once and waits `fixWaitMs` for one, where the fixture
    // states them.
    if (constants?['maxFixAgeMs'] case final Object age) {
      expectAgrees(age, locateMaxFixAge.inMilliseconds);
    }
    if (constants?['fixWaitMs'] case final Object wait) {
      expectAgrees(wait, locateFixWait.inMilliseconds);
    }
    final input = c.inputMap;
    final written = objectOf(input['fix']);
    final GeolocationFix fix;
    if (boolOf(written['ok'])) {
      fix = GeolocationFix.located(
        position: numbersOf(written['position']),
        accuracyMeters: numberOf(written['accuracyMeters']),
      );
    } else {
      final reason = textOf(written['reason']);
      fix = GeolocationFix.refused(
        GeolocationRefusal.values.firstWhere(
          (refusal) => refusal.id == reason,
          orElse: () => fail('`$reason` is no reason a geolocation gives'),
        ),
      );
    }
    final geolocation = OneFix(fix);
    final map = MapEngine(mapClient(), geolocation: geolocation);
    final surface = ScriptedMapSurface(map);
    if (boolOf(input['closed'])) map.close();
    String? refused;
    String? reason;
    try {
      await map.locate();
    } on MapException catch (refusal) {
      refused = refusal.kind.id;
      reason = refusal.reason?.id;
    }
    final framed = surface.frames.lastOrNull;
    map.close();
    expectAgrees(
      {
        'asked': geolocation.asked,
        'framed': framed == null
            ? null
            : {'bounds': framed.bounds, 'maxZoom': framed.fit.maxZoom},
        'reason': reason,
        'refused': refused,
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}

/// What a map answers asked to frame the box [input] states itself, through
/// `fitBounds` on the scripted surface, with [fit] or with no option stated. A
/// refused box frames nothing.
Map<String, Object?> _framedBox(Map<String, Object?> input, CameraFit? fit) {
  final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
  final surface = ScriptedMapSurface(map);
  try {
    map.fitBounds(numbersOf(input['bounds']), fit ?? const CameraFit());
  } on MapException catch (refused) {
    if (surface.frames.isNotEmpty) fail('a refused box was framed');
    return {'drawn': false, 'fit': null, 'refused': refused.kind.id};
  } finally {
    map.close();
  }
  if (surface.frames.length != 1) fail('the box was not framed once');
  final written = input['fit'];
  return {
    'drawn': false,
    'fit': fitOptionsJson(
      surface.frames.single.fit,
      paddingAsOne:
          written is Map<String, Object?> && written['padding'] is num,
    ),
    'refused': null,
  };
}

/// The camera move [pose] states, each of [unstated] left out, or the
/// refusal of a member no `CameraTarget` holds: a centre that is no array of
/// numbers as `position-refused`, and a zoom, a bearing or a pitch that is no
/// number as `number-refused`.
({CameraTarget? target, String? refused}) _target(
  Map<String, Object?> pose,
  Set<String> unstated,
) {
  bool stated(String member) =>
      pose.containsKey(member) && !unstated.contains(member);
  List<double>? center;
  if (stated('center')) {
    center = numbersOrNull(pose['center']);
    if (center == null) return (target: null, refused: 'position-refused');
  }
  final numbers = <String, double>{};
  for (final member in ['zoom', 'bearing', 'pitch']) {
    if (!stated(member)) continue;
    final value = pose[member];
    if (value is! num) return (target: null, refused: 'number-refused');
    numbers[member] = value.toDouble();
  }
  return (
    target: CameraTarget(
      center: center,
      zoom: numbers['zoom'],
      bearing: numbers['bearing'],
      pitch: numbers['pitch'],
    ),
    refused: null,
  );
}

/// The zoom limit [call] states under [key]: left out is kept, `null`
/// released, a number moved to, and anything else `null`, a limit no
/// `ZoomLimit` holds.
ZoomLimit? _limit(Map<String, Object?> call, String key) {
  if (!call.containsKey(key)) return ZoomLimit.kept;
  final written = call[key];
  if (written == null) return ZoomLimit.released;
  if (written is num) return ZoomLimit.zoom(written.toDouble());
  return null;
}
