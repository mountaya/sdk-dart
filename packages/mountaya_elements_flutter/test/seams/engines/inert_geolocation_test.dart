import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

void main() {
  test('answers as a platform with no location services does', () async {
    const geolocation = InertGeolocation();

    expect(
      await geolocation.locate(),
      const GeolocationFix.refused(GeolocationRefusal.noApi),
    );
  });

  test('reads its permission as denied, never still to be asked', () async {
    expect(
      await const InertGeolocation().permission(),
      GeolocationPermission.denied,
    );
  });
}
