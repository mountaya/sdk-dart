import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The language version pub records for a package whose `pubspec.yaml` states [constraint] as its
/// `environment: sdk:`: the major and minor of the lowest SDK the constraint admits, `3.12` for
/// `^3.12.0` and `3.10` for `>=3.10.0 <4.0.0`.
///
/// Throws a [FormatException] where the constraint states no lowest version.
String languageVersionOfConstraint(String constraint) {
  final lowest = RegExp(r'^\s*(?:\^|>=?)?\s*(\d+)\.(\d+)\.\d+')
      .firstMatch(constraint);
  if (lowest == null) {
    throw FormatException(
      'the SDK constraint "$constraint" states no lowest version',
    );
  }
  return '${lowest[1]}.${lowest[2]}';
}

/// The directory of the package [file] belongs to: the nearest directory above it and below
/// [root] that holds a `pubspec.yaml`, or [root] where none does.
String packageDirectoryOf(String file, {required String root}) {
  for (
    var directory = p.dirname(p.normalize(file));
    p.isWithin(root, directory);
    directory = p.dirname(directory)
  ) {
    if (File(p.join(directory, 'pubspec.yaml')).existsSync()) return directory;
  }
  return root;
}

/// [files] grouped by the language version of the package each belongs to, as that package's
/// `pubspec.yaml` states it ([languageVersionOfConstraint]), each group in the order given.
///
/// `dart format` styles a file at its package's language version, which it reads from the package
/// configuration `pub get` writes, and styles a file it finds no configuration for at the newest
/// version its SDK knows, whose style can differ: Trail, an app outside the workspace that only its
/// builds and the analyzer resolve, read as formatted at 3.12 in a tree that had built it and as
/// unformatted at 3.14 in a fresh clone. Read from the pubspec, the version is the same before
/// `pub get` as after it (SPEC.md section 7).
Map<String, List<String>> filesByLanguageVersion(
  List<String> files, {
  required String root,
}) {
  final versions = <String, String>{};
  final groups = <String, List<String>>{};
  for (final file in files) {
    final package = packageDirectoryOf(file, root: root);
    final version = versions[package] ??= _languageVersionOfPackage(package);
    (groups[version] ??= []).add(file);
  }
  return groups;
}

String _languageVersionOfPackage(String directory) {
  final pubspec = File(p.join(directory, 'pubspec.yaml'));
  final document = loadYaml(pubspec.readAsStringSync());
  final environment = document is YamlMap ? document['environment'] : null;
  final sdk = environment is YamlMap ? environment['sdk'] : null;
  if (sdk is! String) {
    throw FormatException('${pubspec.path} states no environment: sdk:');
  }
  return languageVersionOfConstraint(sdk);
}
