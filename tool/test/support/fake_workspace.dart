import 'dart:io';

import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A pure package's pubspec, as a workspace member.
String purePubspec(String name, {List<String> dependencies = const []}) => [
  'name: $name',
  'resolution: workspace',
  'environment:',
  '  sdk: ^3.10.0',
  'dependencies:',
  '  meta: ^1.19.0',
  for (final dependency in dependencies) '  $dependency: 0.1.0',
].join('\n');

/// A Flutter package's pubspec, as a workspace member.
String flutterPubspec(String name, {List<String> dependencies = const []}) => [
  'name: $name',
  'resolution: workspace',
  'environment:',
  '  sdk: ^3.12.0',
  'dependencies:',
  '  flutter:',
  '    sdk: flutter',
  for (final dependency in dependencies) '  $dependency: 0.1.0',
].join('\n');

/// Writes a workspace into a temporary directory, removed when the test ends: the root
/// `pubspec.yaml` listing [members], each with the pubspec given, and every file of [files], keyed
/// by its path relative to the root.
///
/// A path ending in `/` is an empty directory.
Workspace fakeWorkspace(
  Map<String, String> members,
  Map<String, String> files,
) {
  final root = Directory.systemTemp.createTempSync('mountaya_tool_test_');
  addTearDown(() => root.deleteSync(recursive: true));
  final listed = [for (final member in members.keys) '  - $member'].join('\n');
  File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
    'name: fake_workspace\npublish_to: none\nworkspace:\n$listed\n',
  );
  for (final entry in members.entries) {
    File(p.join(root.path, entry.key, 'pubspec.yaml'))
      ..createSync(recursive: true)
      ..writeAsStringSync(entry.value);
  }
  for (final entry in files.entries) {
    final path = p.join(root.path, entry.key);
    if (entry.key.endsWith('/')) {
      Directory(path).createSync(recursive: true);
    } else {
      File(path)
        ..createSync(recursive: true)
        ..writeAsStringSync(entry.value);
    }
  }
  return readWorkspace(root.resolveSymbolicLinksSync());
}
