import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

void main() {
  test('the device\'s own geolocation answers a fix a minute old at once and '
      'waits ten seconds for a new one, as both native SDKs publish it', () {
    expect(locateMaxFixAge, const Duration(seconds: 60));
    expect(locateFixWait, const Duration(seconds: 10));
  });

  group('a geolocation of an app\'s own', () {
    test('answers what its functions answer, each time it is asked', () async {
      var located = 0;
      var read = 0;
      final geolocation = Geolocation.fromFunctions(
        locate: () async {
          located += 1;
          return const GeolocationFix.located(
            position: [6.86, 45.83],
            accuracyMeters: 12,
          );
        },
        permission: () async {
          read += 1;
          return GeolocationPermission.granted;
        },
      );

      expect(
        await geolocation.locate(),
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ),
      );
      expect(await geolocation.permission(), GeolocationPermission.granted);
      await geolocation.locate();
      expect((located, read), (2, 1));
    });

    test('hands on what its functions throw, as they throw it', () async {
      final failure = StateError('no location stack');
      final geolocation = Geolocation.fromFunctions(
        locate: () async => throw failure,
        permission: () async => throw failure,
      );

      await expectLater(geolocation.locate(), throwsA(same(failure)));
      await expectLater(geolocation.permission(), throwsA(same(failure)));
    });
  });
}
