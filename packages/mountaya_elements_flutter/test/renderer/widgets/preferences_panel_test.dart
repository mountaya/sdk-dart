import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  testWidgets('the rows read the set, and a press hands the next one', (
    tester,
  ) async {
    final client = Mountaya(
      credential: Credential.publishable(key: 'pk_test_abc'),
      httpClient: MockClient((_) async => http.Response('{}', 404)),
    );
    final map = MapEngine(client, geolocation: const InertGeolocation());
    UnitPreferences? asked;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: PreferencesPanel(
            preferences: const UnitPreferences(language: 'fr-CA'),
            onPreferencesChanged: (next) => asked = next,
            map: map,
          ),
        ),
      ),
    );
    for (final heading in ['Distance', 'Travel rate', 'Slope', 'Temperature']) {
      expect(find.text(heading), findsOneWidget);
    }
    expect(find.text('Metric'), findsOneWidget);
    expect(find.text('Imperial'), findsOneWidget);

    await tester.tap(find.text('Imperial'));
    expect(asked?.length, 'imperial');
    expect(asked?.language, 'fr-CA');

    await tester.ensureVisible(find.text('Deutsch'));
    await tester.tap(find.text('Deutsch'));
    expect(asked?.language, 'de');
    expect(map.state.labelLanguage, 'de');
    map.close();
    unawaited(client.close());
  });
}
