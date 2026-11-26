import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

Mountaya _client() => Mountaya(
  credential: Credential.publishable(
    key: 'pk_test_abc',
    sessionToken: const SessionToken.value('sess_abc'),
  ),
  httpClient: MockClient((_) async => http.Response('{}', 404)),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(child: child),
);

void main() {
  testWidgets('zoom out is disabled at the window floor, zoom in steps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    await tester.pumpWidget(_host(ZoomControl(map: map)));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom out')),
      isSemantics(isEnabled: false, isButton: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom in')),
      isSemantics(isEnabled: true, isButton: true),
    );
    await tester.tap(find.bySemanticsLabel('Zoom out'));
    expect(surface.moves, isEmpty);

    await tester.tap(find.bySemanticsLabel('Zoom in'));
    await tester.pump();
    expect(map.state.camera.zoom, 1);
    expect(surface.moves.single.target, const CameraTarget(zoom: 1));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom out')),
      isSemantics(isEnabled: true),
    );

    map.setZoomBounds(max: const ZoomLimit.zoom(1));
    // The state arrives on the engine's stream, then draws the next frame.
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom in')),
      isSemantics(isEnabled: false),
    );
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('a handler stands in for the map, and words can be replaced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    var zoomedIn = 0;
    await tester.pumpWidget(
      _host(
        ZoomControl(
          map: map,
          onZoomInTap: () => zoomedIn += 1,
          strings: const {'controls.zoomIn': 'Plus près'},
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Plus près'));
    expect(zoomedIn, 1);
    expect(surface.moves, isEmpty);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('with neither a map nor a handler both halves are inert', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const ZoomControl()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom in')),
      isSemantics(isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('enabled false disables both halves', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _host(
        ZoomControl(
          enabled: false,
          onZoomInTap: () => taps += 1,
          onZoomOutTap: () => taps += 1,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Zoom in'), warnIfMissed: false);
    await tester.tap(find.bySemanticsLabel('Zoom out'), warnIfMissed: false);
    expect(taps, 0);
    semantics.dispose();
  });

  testWidgets('with animations off a step jumps', (tester) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    final map = MapEngine(client, geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(ZoomControl(map: map)),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Zoom in'));
    await tester.pump();
    expect(surface.moves.single.motion, CameraMotion.jump);
    expect(map.state.camera.zoom, 1);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });
}
