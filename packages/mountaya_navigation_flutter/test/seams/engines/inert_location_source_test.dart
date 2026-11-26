import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('an inert source states no position, whatever it is asked', () {
    fakeAsync((async) {
      const source = InertLocationSource();
      final stated = <List<double>>[];
      final route = switch (followedRouteOf(
        const NavigationRoute(
          line: [
            [0, 0],
            [0.01, 0],
          ],
        ),
      )) {
        final followed? => followed,
        null => throw StateError('no route to follow'),
      };

      source
        ..start(stated.add)
        ..start(stated.add)
        ..follow(route)
        ..stop()
        ..follow(null)
        ..stop();
      async.elapse(const Duration(minutes: 1));

      expect(stated, isEmpty);
      expect(async.pendingTimers, isEmpty);
      expect(identical(source, const InertLocationSource()), isTrue);
    });
  });
}
