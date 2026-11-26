/// The changelog gate of SPEC.md section 10, run as `mise run lint:changelog`.
library;

import 'dart:io';

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/changelog.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Holds CHANGELOG.md at the root to Keep a Changelog: its title and preamble, one
`## [Unreleased]` section first, every other section a released version and its date,
newest first, and no heading Keep a Changelog does not know.

  dart run tool/lint_changelog.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, (workspace) {
      final file = File(p.join(workspace.root, 'CHANGELOG.md'));
      return checkChangelog(file.existsSync() ? file.readAsStringSync() : null);
    });
