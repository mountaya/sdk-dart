import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('each failure says what happened and ends on what to do', () {
    expect(
      const LocationException(LocationExceptionKind.noProvider).message,
      allOf(
        contains('no satellite positioning'),
        contains('ReplayLocationSource'),
      ),
    );
    expect(
      const LocationException(LocationExceptionKind.permissionRevoked).message,
      allOf(contains('revoked'), contains('recheckPermission()')),
    );
    expect(
      const LocationException(LocationExceptionKind.providerDisabled).message,
      contains('turned off'),
    );
    expect(
      const LocationException(
        LocationExceptionKind.platformFailed,
        detail: 'kCLErrorDomain 0: unknown',
      ).message,
      allOf(contains('(kCLErrorDomain 0: unknown)'), contains('keeps reading')),
    );
    expect(
      const LocationException(LocationExceptionKind.platformFailed).message,
      isNot(contains('(')),
    );
    expect(
      const LocationException(
        LocationExceptionKind.backgroundUndeclared,
      ).message,
      allOf(
        contains('UIBackgroundModes'),
        contains('ACCESS_BACKGROUND_LOCATION'),
        contains('while the app is in use'),
      ),
    );
    expect(
      const LocationException(LocationExceptionKind.audioUndeclared).message,
      allOf(contains('`audio`'), contains('says nothing')),
    );
  });

  test('a failure this build does not know is named by its kind', () {
    final later = const LocationException(
      'satelliteJammed' as LocationExceptionKind,
    );

    expect(later.message, contains('(satelliteJammed)'));
    expect(
      later.toString(),
      startsWith('LocationException(satelliteJammed): '),
    );
  });

  test('two are equal where they hold one kind and one detail', () {
    const revoked = LocationException(
      LocationExceptionKind.permissionRevoked,
      detail: 'uid 10123',
    );

    expect(
      revoked,
      const LocationException(
        LocationExceptionKind.permissionRevoked,
        detail: 'uid 10123',
      ),
    );
    expect(
      revoked.hashCode,
      const LocationException(
        LocationExceptionKind.permissionRevoked,
        detail: 'uid 10123',
      ).hashCode,
    );
    expect(
      revoked,
      isNot(const LocationException(LocationExceptionKind.permissionRevoked)),
    );
    expect(
      revoked,
      isNot(
        const LocationException(
          LocationExceptionKind.providerDisabled,
          detail: 'uid 10123',
        ),
      ),
    );
  });

  test('it is an Exception a caller is meant to handle, and reads its kind '
      'and message in a log', () {
    const disabled = LocationException(LocationExceptionKind.providerDisabled);

    expect(disabled, isA<Exception>());
    expect(
      disabled.toString(),
      'LocationException(providerDisabled): ${disabled.message}',
    );
  });
}
