import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

void main() {
  group('a fix', () {
    test('is equal to one at the same place and accuracy', () {
      const fix = GeolocationFix.located(
        position: [6.86, 45.83],
        accuracyMeters: 12,
      );

      expect(
        fix,
        const GeolocationLocated(position: [6.86, 45.83], accuracyMeters: 12),
      );
      expect(
        fix.hashCode,
        const GeolocationLocated(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ).hashCode,
      );
      expect(
        fix,
        isNot(
          const GeolocationFix.located(
            position: [6.86, 45.83],
            accuracyMeters: 13,
          ),
        ),
      );
      expect(
        fix,
        isNot(
          const GeolocationFix.located(
            position: [6.86, 45.84],
            accuracyMeters: 12,
          ),
        ),
      );
    });

    test('compares NaN the same as NaN and 0 another than -0', () {
      expect(
        const GeolocationFix.located(
          position: [double.nan, 0.0],
          accuracyMeters: double.nan,
        ),
        const GeolocationFix.located(
          position: [double.nan, 0.0],
          accuracyMeters: double.nan,
        ),
      );
      expect(
        const GeolocationFix.located(position: [0.0, 0.0], accuracyMeters: 0),
        isNot(
          const GeolocationFix.located(
            position: [-0.0, 0.0],
            accuracyMeters: 0,
          ),
        ),
      );
    });

    test('is never equal to a refusal', () {
      expect(
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ),
        isNot(const GeolocationFix.refused(GeolocationRefusal.denied)),
      );
    });
  });

  group('a refusal', () {
    test('is equal to one of the same reason', () {
      expect(
        const GeolocationFix.refused(GeolocationRefusal.unavailable),
        const GeolocationRefused(GeolocationRefusal.unavailable),
      );
      expect(
        const GeolocationFix.refused(GeolocationRefusal.unavailable),
        isNot(const GeolocationFix.refused(GeolocationRefusal.noApi)),
      );
    });

    test('names its reason as the contract spells it', () {
      expect(GeolocationRefusal.values.map((reason) => reason.id), [
        'denied',
        'no_api',
        'unavailable',
      ]);
    });
  });

  test('a switch over a fix reads every kind', () {
    String describe(GeolocationFix fix) => switch (fix) {
      GeolocationLocated(:final position, :final accuracyMeters) =>
        '$position within $accuracyMeters',
      GeolocationRefused(:final reason) => reason.id,
    };

    expect(
      describe(
        const GeolocationFix.located(
          position: [6.86, 45.83],
          accuracyMeters: 12,
        ),
      ),
      '[6.86, 45.83] within 12.0',
    );
    expect(
      describe(const GeolocationFix.refused(GeolocationRefusal.noApi)),
      'no_api',
    );
  });
}
