import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('each kind is spelled as sdk-kotlin and sdk-swift spell theirs', () {
    expect(
      [
        LocationExceptionKind.noProvider,
        LocationExceptionKind.permissionRevoked,
        LocationExceptionKind.providerDisabled,
        LocationExceptionKind.platformFailed,
        LocationExceptionKind.backgroundUndeclared,
        LocationExceptionKind.audioUndeclared,
      ].map((kind) => kind.value),
      [
        'noProvider',
        'permissionRevoked',
        'providerDisabled',
        'platformFailed',
        'backgroundUndeclared',
        'audioUndeclared',
      ],
    );
  });

  test('a switch over the failures ends in a default arm, which a failure a '
      'later build adds reaches', () {
    String read(LocationExceptionKind failure) => switch (failure) {
      LocationExceptionKind.providerDisabled => 'off',
      _ => 'other',
    };

    expect(read(LocationExceptionKind.providerDisabled), 'off');
    expect(read('satelliteJammed' as LocationExceptionKind), 'other');
  });
}
