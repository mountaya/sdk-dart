/// Formats every hand-written Dart file of the repository with `dart format`, at its own page
/// width, 80, and leaves the printed files alone: the printer's `lib/src/generated/` and the
/// elements' tables, which `generate:check` holds byte for byte, and Pigeon's output (SPEC.md
/// sections 3 and 10).
///
/// Each file is formatted at the language version its own package's pubspec states, the one
/// `pub get` would record, so a package nothing has resolved yet, Trail among them, is formatted as
/// it will be once resolved rather than at the newest version the SDK knows (SPEC.md section 7).
///
///     dart run tool/format.dart [--check]
///
/// `--check` rewrites nothing and fails where a file is not formatted (`mise run lint:format`);
/// without it, the files are rewritten in place (`mise run format`).
library;

import 'dart:io';

import 'package:mountaya_tool/src/workspace/rules/language_version.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/source_files.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    stdout.writeln(
      'Formats every hand-written Dart file with dart format, printed files left out.\n\n'
      '  dart run tool/format.dart [--check]\n\n'
      '--check rewrites nothing and fails where a file is not formatted.',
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
  final files = handWrittenDartFiles(workspace);
  final groups = filesByLanguageVersion(files, root: root).entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  stdout.writeln(
    '${check ? 'lint:format' : 'format'}: ${files.length} hand-written files, each at its '
    "package's language version (${groups.map((group) => group.key).join(', ')}); printed "
    'files are held by generate:check and left out',
  );
  var code = 0;
  for (final MapEntry(key: version, value: group) in groups) {
    final process = await Process.start(
      'dart',
      [
        'format',
        '--language-version=$version',
        if (check) ...['--output=none', '--set-exit-if-changed'],
        for (final file in group) p.relative(file, from: root),
      ],
      workingDirectory: root,
      mode: ProcessStartMode.inheritStdio,
    );
    final exit = await process.exitCode;
    if (exit != 0) code = exit;
  }
  if (code != 0) {
    stdout.writeln(
      check
          ? '✗ lint:format fails: the files named above are not formatted; `mise run format` rewrites them.'
          : '✗ format failed.',
    );
    exitCode = code;
  }
}
