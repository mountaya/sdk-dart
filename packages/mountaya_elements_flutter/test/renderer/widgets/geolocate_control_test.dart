import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/token_color.dart';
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
  testWidgets('a refused permission says location is blocked, without asking', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final client = _client();
    var located = 0;
    final map = MapEngine(
      client,
      geolocation: Geolocation.fromFunctions(
        locate: () async {
          located += 1;
          return const GeolocationFix.refused(GeolocationRefusal.denied);
        },
        permission: () async => GeolocationPermission.denied,
      ),
    );
    ScriptedMapSurface(map);
    Object? failed;
    await tester.pumpWidget(
      _host(GeolocateControl(map: map, onError: (error) => failed = error)),
    );
    await tester.pump();
    await tester.pump();
    expect(located, 0);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Show my location')),
      isSemantics(
        isEnabled: true,
        hint: 'Location is blocked. Allow it in your settings.',
      ),
    );

    await tester.tap(find.bySemanticsLabel('Show my location'));
    await tester.pump();
    await tester.pump();
    expect(located, 1);
    expect(failed, isA<MapException>());
    map.close();
    unawaited(client.close());
    semantics.dispose();
  });

  testWidgets('a fix out draws the control busy until it settles', (
    tester,
  ) async {
    final client = _client();
    final fix = Completer<GeolocationFix>();
    final map = MapEngine(
      client,
      geolocation: Geolocation.fromFunctions(
        locate: () => fix.future,
        permission: () async => GeolocationPermission.granted,
      ),
    );
    final surface = ScriptedMapSurface(map);
    Color? face() => tester.widget<Glyph>(find.byType(Glyph)).color;
    final idle = tokenColor(
      ElementTokens.standard.controlFg,
      ThemeScheme.light,
    );
    final busy = tokenColor(ElementTokens.standard.accent, ThemeScheme.light);
    await tester.pumpWidget(_host(GeolocateControl(map: map)));
    expect(face(), idle);
    await tester.tap(find.byType(GeolocateControl));
    await tester.pump();
    await tester.pump();
    expect(face(), busy);
    fix.complete(
      const GeolocationFix.located(position: [6.86, 45.83], accuracyMeters: 20),
    );
    await tester.pump();
    await tester.pump();
    expect(face(), idle);
    expect(surface.frames, hasLength(1));
    map.close();
    unawaited(client.close());
  });

  testWidgets('a handler stands in for the fix', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _host(GeolocateControl(onTap: () => taps += 1, isLocating: true)),
    );
    await tester.tap(find.bySemanticsLabel('Show my location'));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('with animations off the fix is framed at once', (tester) async {
    final client = _client();
    final map = MapEngine(
      client,
      geolocation: Geolocation.fromFunctions(
        locate: () async => const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 20,
        ),
        permission: () async => GeolocationPermission.granted,
      ),
    );
    final surface = ScriptedMapSurface(map);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _host(GeolocateControl(map: map)),
      ),
    );
    await tester.tap(find.byType(GeolocateControl));
    await tester.pump();
    await tester.pump();
    expect(surface.frames.single.fit.duration, Duration.zero);
    map.close();
    unawaited(client.close());
  });
}
