import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../contracts/workspace.dart';

/// Returns the repository's root: the nearest directory at or above [start] whose `pubspec.yaml`
/// declares `workspace:`, or `null` where there is none.
String? locateWorkspaceRoot([String? start]) {
  var directory = Directory(start ?? Directory.current.path).absolute;
  while (true) {
    final pubspec = File(p.join(directory.path, 'pubspec.yaml'));
    if (pubspec.existsSync() &&
        _declaresWorkspace(pubspec.readAsStringSync())) {
      return p.normalize(directory.path);
    }
    final parent = directory.parent;
    if (parent.path == directory.path) return null;
    directory = parent;
  }
}

bool _declaresWorkspace(String pubspec) {
  final document = loadYaml(pubspec);
  return document is YamlMap && document['workspace'] is YamlList;
}

/// Reads the workspace rooted at [root]: the members its `pubspec.yaml` lists under
/// `workspace:`, each read from its own `pubspec.yaml`.
///
/// The list is never kept by hand anywhere else, so a member added to the root is a member every
/// gate reads (SPEC.md section 7). Throws a [FormatException] where the root declares no
/// workspace or a member has no readable `pubspec.yaml`.
Workspace readWorkspace(String root) {
  final rootPubspec = File(p.join(root, 'pubspec.yaml'));
  final document = loadYaml(rootPubspec.readAsStringSync());
  if (document is! YamlMap || document['workspace'] is! YamlList) {
    throw FormatException('${rootPubspec.path} declares no workspace:');
  }
  final listed = document['workspace'] as YamlList;
  return Workspace(
    root: p.normalize(p.absolute(root)),
    members: [for (final entry in listed) _readMember(root, '$entry')],
  );
}

WorkspaceMember _readMember(String root, String listed) {
  final relativePath = p.posix.normalize(listed);
  final directory = p.normalize(p.absolute(p.join(root, relativePath)));
  final file = File(p.join(directory, 'pubspec.yaml'));
  if (!file.existsSync()) {
    throw FormatException(
      'the workspace lists $listed, which has no pubspec.yaml',
    );
  }
  final pubspec = loadYaml(file.readAsStringSync());
  if (pubspec is! YamlMap || pubspec['name'] is! String) {
    throw FormatException('${file.path} names no package');
  }
  final dependencies = _names(pubspec['dependencies']);
  final devDependencies = _names(pubspec['dev_dependencies']);
  return WorkspaceMember(
    name: pubspec['name'] as String,
    directory: directory,
    relativePath: relativePath,
    usesFlutter: dependencies.contains('flutter'),
    dependencies: dependencies,
    devDependencies: devDependencies,
    isPublished: pubspec['publish_to'] != 'none',
  );
}

Set<String> _names(Object? section) => switch (section) {
  final YamlMap map => {for (final key in map.keys) '$key'},
  _ => const {},
};
