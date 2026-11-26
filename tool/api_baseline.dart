/// The public API baseline of SPEC.md section 7, run as `mise run api:check`, and as
/// `mise run api:update` to rewrite it.
library;

import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/engines/workspace_analysis.dart';
import 'package:mountaya_tool/src/gates/rules/api_text.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Prints each public library's exported declarations, read from the analyzer, into
tool/api/<package>.txt for every published package, and fails where the printed text differs
from the baseline kept there. MOUNTAYA_API_BASELINE=write (`mise run api:update`) rewrites the
baselines after a deliberate change; a break needs the version bump SPEC.md section 10 names.

  dart run tool/api_baseline.dart''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) async {
  final write = Platform.environment['MOUNTAYA_API_BASELINE'] == 'write';
  final findings = <Finding>[];
  final notes = <String>[];
  final analysis = WorkspaceAnalysis.open([
    for (final member in workspace.packages) member.directory,
  ]);
  var libraryCount = 0;
  try {
    for (final member in workspace.packages) {
      final lib = Directory(member.resolve('lib'));
      final libraries = <String, List<String>>{};
      if (lib.existsSync()) {
        for (final entry
            in lib.listSync()..sort((a, b) => a.path.compareTo(b.path))) {
          if (entry is! File || !entry.path.endsWith('.dart')) continue;
          final uri = 'package:${member.name}/${p.basename(entry.path)}';
          final library = await analysis.library(member.directory, uri);
          if (library == null) {
            findings.add(
              Finding(
                workspace.relative(entry.path),
                'does not resolve: run `flutter pub get` at the root',
              ),
            );
            continue;
          }
          libraryCount += 1;
          libraries[uri] = exportedApi(library);
        }
      }
      final printed = apiBaseline(member.name, libraries);
      final relative = 'tool/api/${member.name}.txt';
      final file = File(p.join(workspace.root, relative));
      final current = file.existsSync() ? file.readAsStringSync() : null;
      if (current == printed) continue;
      if (write) {
        file
          ..createSync(recursive: true)
          ..writeAsStringSync(printed);
        notes.add('rewrote $relative');
      } else {
        findings.add(
          Finding(
            relative,
            current == null
                ? 'no baseline yet: `mise run api:update` writes it'
                : 'the public API differs from the baseline: review the change, and after a '
                      'deliberate one run `mise run api:update`; a break needs the version bump '
                      'SPEC.md section 10 names',
          ),
        );
      }
    }
  } finally {
    await analysis.close();
  }
  return GateReport(
    gate: 'api:check',
    checked:
        '$libraryCount public libraries of ${workspace.packages.length} packages',
    findings: findings,
    notes: notes,
  );
});
