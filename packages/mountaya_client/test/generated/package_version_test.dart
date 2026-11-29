import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_client/src/generated/package_version.dart';
import 'package:test/test.dart';

/// The form the API reads a version in (`transport.client-header`): `MAJOR.MINOR.PATCH`, each
/// part one to nine ASCII digits with no leading zero but a lone `0`. A version in any other
/// form, a prerelease's or a build's suffix among them, reads as this SDK with no version.
final RegExp _releaseVersion = RegExp(
  r'^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$',
);

/// `packageVersion` is printed from this package's pubspec, which the release writes, so the
/// version every request names the SDK by is the one the packages are published at.
void main() {
  test("packageVersion is the version this package's pubspec names", () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec)?[1];
    expect(version, isNotNull);
    expect(packageVersion, version);
    expect(clientIdentity, 'mountaya-dart/$version');
    expect(packageVersion, isNot(schemaVersion));
  });

  test('packageVersion is in the form the API reads', () {
    expect(
      _releaseVersion.hasMatch(packageVersion),
      isTrue,
      reason: packageVersion,
    );
  });

  test(
    'the form the API reads is three parts of one to nine digits, no leading zero',
    () {
      for (final version in const [
        '0.0.0',
        '0.2.0',
        '1.10.0',
        '999999999.999999999.999999999',
      ]) {
        expect(_releaseVersion.hasMatch(version), isTrue, reason: version);
      }
      for (final version in const [
        '0.2.0-SNAPSHOT',
        '1.2.0-rc.1',
        '1.2.0+build.7',
        'v0.2.0',
        '01.2.0',
        '1.02.0',
        '1.2',
        '1.2.0.0',
        '1000000000.0.0',
        '1.2.0\n',
        '',
      ]) {
        expect(_releaseVersion.hasMatch(version), isFalse, reason: version);
      }
    },
  );
}
