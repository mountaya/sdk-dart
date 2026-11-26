/// Prints each plugin's channel with Pigeon, from the declaration under its `pigeons/`, into the
/// Dart, Swift and Kotlin sides the declaration names (SPEC.md section 3): `mise run generate`
/// runs it, and `mise run generate:check` runs it with `--check`.
///
///     dart run tool/pigeon.dart [--check]
///
/// Each run is `dart run pigeon --input pigeons/messages.dart` inside the plugin's directory, on
/// the Pigeon the workspace's lock pins. `--check` puts every printed file back as it found it,
/// lists every one Pigeon prints otherwise, and fails where one differs.
library;

import 'dart:io';

import 'package:mountaya_tool/src/workspace/rules/printed_snapshot.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    stdout.writeln(
      'Prints each plugin\'s channel with Pigeon from pigeons/messages.dart.\n\n'
      '  dart run tool/pigeon.dart [--check]\n\n'
      '--check changes nothing and fails where a printed file differs.',
    );
    return;
  }
  final check = arguments.contains('--check');
  final root = locateWorkspaceRoot();
  if (root == null) {
    stderr.writeln(
      'No pubspec.yaml declaring workspace: at or above ${Directory.current.path}.',
    );
    exitCode = 1;
    return;
  }
  final workspace = readWorkspace(root);
  final differences = <String>[];
  var plugins = 0;
  for (final member in workspace.packages) {
    final declaration = File(
      member.resolve(p.join('pigeons', 'messages.dart')),
    );
    if (!declaration.existsSync()) continue;
    plugins += 1;
    final before = pigeonOutputs(member.directory);
    stdout.writeln(
      '▸ ${member.name}: dart run pigeon --input pigeons/messages.dart',
    );
    final result = await Process.run('dart', const [
      'run',
      'pigeon',
      '--input',
      'pigeons/messages.dart',
    ], workingDirectory: member.directory);
    final after = pigeonOutputs(member.directory);
    if (check) {
      // Put back what was there, and remove what the check printed anew.
      for (final path in after.keys) {
        final file = File(p.join(member.directory, path));
        final original = before[path];
        if (original == null) {
          file.deleteSync();
        } else {
          file.writeAsStringSync(original);
        }
      }
      for (final entry in before.entries) {
        File(p.join(member.directory, entry.key))
          ..createSync(recursive: true)
          ..writeAsStringSync(entry.value);
      }
    }
    if (result.exitCode != 0) {
      stdout.write('${result.stdout}${result.stderr}');
      differences.add(
        '${member.relativePath}: Pigeon failed (exit ${result.exitCode})',
      );
      continue;
    }
    for (final difference in printedDifferences(before, after)) {
      differences.add('${member.relativePath}/$difference');
    }
  }
  if (!check) {
    stdout.writeln(
      differences.isEmpty
          ? '✓ pigeon: $plugins channels printed, nothing changed.'
          : '✓ pigeon: $plugins channels printed:\n  ${differences.join('\n  ')}',
    );
    if (differences.any((line) => line.contains('Pigeon failed'))) exitCode = 1;
    return;
  }
  if (differences.isEmpty) {
    stdout.writeln(
      '✓ pigeon: $plugins channels agree with what their declarations print.',
    );
  } else {
    stdout.writeln('✗ pigeon: what the declarations print differs:');
    for (final difference in differences) {
      stdout.writeln('  $difference');
    }
    stdout.writeln('  `mise run generate` prints them; review the diff.');
    exitCode = 1;
  }
}
