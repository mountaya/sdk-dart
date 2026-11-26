import 'dart:io';

import 'package:yaml/yaml.dart';

import '../../workspace/contracts/workspace.dart';
import '../contracts/gate_report.dart';

/// The document that states the floors, the root's README: the one prose copy of them SPEC.md
/// section 2 allows, held to the files that state each.
const String floorsDocument = 'README.md';

/// The header of the table [floorsDocument] states each published package's floors in, its
/// columns in this order.
const List<String> floorsColumns = [
  'Package',
  'Dart',
  'Flutter',
  'iOS',
  'Android',
];

/// What a cell holds where a package states no floor of its own in that column: a pure package's
/// Flutter, iOS and Android, written as a word as the native SDKs' tables write every cell.
const String noFloor = 'none';

/// One floor as a package's build files state it: [value], written as the table writes it, or
/// [noFloor], and the files that state it, relative to the root, none where none does.
typedef StatedFloor = ({String value, List<String> sources});

/// One row of the floors table: the packages its first cell names, each in backticks, its four
/// cells as written, Dart, Flutter, iOS and Android, and the line it stands on, counted from 1.
typedef FloorsRow = ({List<String> packages, List<String> floors, int line});

/// The floors table of [markdown], its rows in order: the first table headed by [floorsColumns].
///
/// `null` where the document holds none.
///
/// Throws a [FormatException] for a row that does not hold one cell per column.
List<FloorsRow>? floorsTableIn(String markdown) {
  final lines = markdown.split('\n');
  for (var index = 0; index + 1 < lines.length; index += 1) {
    if (!_sameCells(_cells(lines[index]), floorsColumns)) continue;
    final delimiter = _cells(lines[index + 1]);
    if (delimiter.length != floorsColumns.length ||
        !delimiter.every(RegExp(r'^:?-{3,}:?$').hasMatch)) {
      continue;
    }
    final rows = <FloorsRow>[];
    for (
      var at = index + 2;
      at < lines.length && lines[at].trimLeft().startsWith('|');
      at += 1
    ) {
      final cells = _cells(lines[at]);
      if (cells.length != floorsColumns.length) {
        throw FormatException(
          '$floorsDocument:${at + 1}: a row of the floors table holds ${cells.length} cells, '
          'where it has ${floorsColumns.length} columns',
        );
      }
      rows.add((
        packages: [
          for (final match in RegExp('`([^`]+)`').allMatches(cells.first))
            match.group(1) ?? '',
        ],
        floors: cells.sublist(1),
        line: at + 1,
      ));
    }
    return rows;
  }
  return null;
}

/// The release a version constraint admits first, written as the table writes it: `3.10` for
/// `^3.10.0` or `>=3.10.0 <4.0.0`, and `3.10.1` where its patch is not 0.
///
/// `null` where it states no lower bound.
String? lowestRelease(String constraint) {
  final match = RegExp(r'(?:\^|>=)\s*(\d+)\.(\d+)\.(\d+)')
      .firstMatch(constraint);
  if (match == null) return null;
  final (major, minor, patch) = (
    match.group(1),
    match.group(2),
    match.group(3),
  );
  return patch == '0' ? '$major.$minor' : '$major.$minor.$patch';
}

/// What [member]'s own files state as its floors, in the table's order: the Dart and Flutter
/// releases its pubspec's `environment` admits first ([lowestRelease]), the iOS deployment target
/// its Swift package's `.iOS("…")` and its pod's `platform` state, and the Android API level its
/// Gradle build's `minSdk` states, written `API level <n>`; [noFloor] where it states none, as a
/// pure package states no Flutter, iOS or Android floor.
///
/// Throws a [FormatException] where a file states a floor in a form this check does not read, or
/// where the Swift package and the pod state two iOS floors, since a plugin builds for one iOS
/// whichever of the two an app builds it through.
List<StatedFloor> floorsOf(Workspace workspace, WorkspaceMember member) {
  String shown(String file) => workspace.relative(file);
  final pubspecFile = member.resolve('pubspec.yaml');
  final environment = switch (loadYaml(File(pubspecFile).readAsStringSync())) {
    {'environment': final Map<Object?, Object?> environment} => environment,
    _ => const <Object?, Object?>{},
  };
  StatedFloor fromPubspec(String key) {
    final constraint = environment[key];
    if (constraint == null) return (value: noFloor, sources: const []);
    final lowest = lowestRelease('$constraint');
    if (lowest == null) {
      throw FormatException(
        '${shown(pubspecFile)}: `environment.$key` states no release it admits first, '
        '`^<version>` or `>=<version>`',
      );
    }
    return (value: lowest, sources: [shown(pubspecFile)]);
  }

  StatedFloor ios() {
    final package = File(member.resolve('ios/${member.name}/Package.swift'));
    final pod = File(member.resolve('ios/${member.name}.podspec'));
    final stated = <String, String>{};
    if (package.existsSync()) {
      stated[shown(package.path)] = _statedIn(
        package,
        RegExp(r'''\.iOS\(\s*"([0-9.]+)"\s*\)'''),
        shown(package.path),
        '`.iOS("<version>")`',
      );
    }
    if (pod.existsSync()) {
      stated[shown(pod.path)] = _statedIn(
        pod,
        RegExp(
          r'''(?:\.platform\s*=\s*:ios,|\.ios\.deployment_target\s*=)\s*['"]([0-9.]+)['"]''',
        ),
        shown(pod.path),
        "`platform = :ios, '<version>'`",
      );
    }
    if (stated.isEmpty) return (value: noFloor, sources: const []);
    if (stated.values.toSet().length > 1) {
      final each = [
        for (final MapEntry(:key, :value) in stated.entries)
          '$key states iOS $value',
      ];
      throw FormatException(
        '${each.join(' where ')}: a plugin builds for one iOS, through Swift Package Manager or '
        'CocoaPods',
      );
    }
    return (value: stated.values.first, sources: [...stated.keys]);
  }

  StatedFloor android() {
    for (final name in ['build.gradle.kts', 'build.gradle']) {
      final build = File(member.resolve('android/$name'));
      if (!build.existsSync()) continue;
      final level = _statedIn(
        build,
        RegExp(r'minSdk(?:Version)?\s*=?\s*(\d+)'),
        shown(build.path),
        '`minSdk = <level>`',
      );
      return (value: 'API level $level', sources: [shown(build.path)]);
    }
    return (value: noFloor, sources: const []);
  }

  return [fromPubspec('sdk'), fromPubspec('flutter'), ios(), android()];
}

/// Holds the floors table of [readme], the root's README, to the files that state each floor
/// (SPEC.md section 2): every package the workspace publishes named in one row, and each of its
/// cells the floor [floorsOf] reads, so the README's one prose copy never trails the next bump.
///
/// Answers the findings and the packages it held.
({List<Finding> findings, int held}) checkReadmeFloors(
  Workspace workspace,
  String readme,
) {
  final List<FloorsRow>? rows;
  try {
    rows = floorsTableIn(readme);
  } on FormatException catch (error) {
    return (findings: [Finding(floorsDocument, error.message)], held: 0);
  }
  if (rows == null) {
    return (
      findings: [
        Finding(
          floorsDocument,
          'states no floors table, headed `| ${floorsColumns.join(' | ')} |`: state each '
          'published package\'s floors there, the one prose copy of them SPEC.md section 2 allows',
        ),
      ],
      held: 0,
    );
  }
  final findings = <Finding>[];
  final published = {
    for (final member in workspace.packages) member.name: member,
  };
  final named = <String>{};
  for (final row in rows) {
    for (final name in row.packages) {
      final member = published[name];
      if (member == null) {
        findings.add(
          Finding(
            floorsDocument,
            '`$name` is no package this repository publishes: name one of '
            '${published.keys.join(', ')}',
            line: row.line,
          ),
        );
        continue;
      }
      if (!named.add(name)) {
        findings.add(
          Finding(
            floorsDocument,
            'names `$name` in a second row: one row states a package\'s floors',
            line: row.line,
          ),
        );
        continue;
      }
      final List<StatedFloor> stated;
      try {
        stated = floorsOf(workspace, member);
      } on FormatException catch (error) {
        findings.add(Finding(floorsDocument, error.message, line: row.line));
        continue;
      }
      for (final (index, floor) in stated.indexed) {
        final written = row.floors[index];
        if (written == floor.value) continue;
        final column = floorsColumns[index + 1];
        findings.add(
          Finding(floorsDocument, switch (floor.sources) {
            [] =>
              '`$name` states no $column floor of its own, so its cell is $noFloor, where the '
                  'table writes ${written.isEmpty ? 'nothing' : written}',
            final sources =>
              '`$name`\'s $column floor is ${floor.value}, as ${sources.join(' and ')} '
                  '${sources.length == 1 ? 'states' : 'state'} it, where the table writes '
                  '${written.isEmpty ? 'nothing' : written}',
          }, line: row.line),
        );
      }
    }
  }
  for (final name in published.keys) {
    if (named.contains(name)) continue;
    findings.add(
      Finding(
        floorsDocument,
        'the floors table names no row for `$name`: state its floors there',
        line: rows.isEmpty ? null : rows.first.line - 2,
      ),
    );
  }
  return (findings: findings, held: named.length);
}

/// The one floor [file] states, the first group of [pattern], as [shown] names the file.
///
/// Throws a [FormatException] where it states none in that form, [form].
String _statedIn(File file, RegExp pattern, String shown, String form) {
  final match = pattern.firstMatch(file.readAsStringSync());
  final value = match?.group(1);
  if (value == null) {
    throw FormatException(
      '$shown states its floor in no form this check reads, $form',
    );
  }
  return value;
}

/// The cells of a Markdown table's [line], trimmed, or none where it is no table row.
List<String> _cells(String line) {
  final trimmed = line.trim();
  if (trimmed.length < 2 ||
      !trimmed.startsWith('|') ||
      !trimmed.endsWith('|')) {
    return const [];
  }
  return [
    for (final cell in trimmed.substring(1, trimmed.length - 1).split('|'))
      cell.trim(),
  ];
}

/// Whether [cells] are [expected], in order.
bool _sameCells(List<String> cells, List<String> expected) {
  if (cells.length != expected.length) return false;
  for (final (index, cell) in cells.indexed) {
    if (cell != expected[index]) return false;
  }
  return true;
}
