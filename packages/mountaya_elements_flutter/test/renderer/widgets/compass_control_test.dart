import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/compass_rose.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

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
  testWidgets('the rose turns against the bearing, a press resets north', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    final map = MapEngine(
      client,
      camera: const CameraPose(
        center: [6, 45],
        zoom: 10,
        pitch: 30,
        bearing: 90,
      ),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map);
    await tester.pumpWidget(_host(CompassControl(map: map)));
    expect(tester.widget<CompassRose>(find.byType(CompassRose)).bearing, 90);

    await tester.tap(find.bySemanticsLabel('Reset bearing to north'));
    await tester.pump();
    await tester.pump();
    expect(map.state.camera.bearing, 0);
    expect(map.state.camera.pitch, 0);
    expect(
      surface.moves.single.target,
      const CameraTarget(bearing: 0, pitch: 0),
    );
    expect(tester.widget<CompassRose>(find.byType(CompassRose)).bearing, 0);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('a handler stands in for the reset', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(_host(CompassControl(onTap: () => taps += 1)));
    await tester.tap(find.bySemanticsLabel('Reset bearing to north'));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('with animations off the reset jumps', (tester) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    final map = MapEngine(
      client,
      camera: const CameraPose(
        center: [6, 45],
        zoom: 10,
        pitch: 0,
        bearing: 90,
      ),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(CompassControl(map: map)),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Reset bearing to north'));
    await tester.pump();
    expect(surface.moves.single.motion, CameraMotion.jump);
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });
}
