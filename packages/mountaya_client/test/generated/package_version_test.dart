import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_client/src/generated/package_version.dart';
import 'package:test/test.dart';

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
}
