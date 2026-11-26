import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test(
    'reads the engine state first and follows it while listened to',
    () async {
      final engine = ScriptedNavigationEngine<String>();
      final listenable = engine.asValueListenable();
      expect(listenable.value, engine.state);
      var told = 0;
      void listener() => told++;
      listenable.addListener(listener);
      engine.start('route');
      await Future<void>.delayed(Duration.zero);
      expect(told, greaterThan(0));
      expect(listenable.value, engine.state);
      listenable.removeListener(listener);
      engine.close();
    },
  );
}
