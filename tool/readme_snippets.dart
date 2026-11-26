/// The README's snippets, printed into the outside-in consumers that compile them (SPEC.md
/// section 10), and its floors table, held to the files that state each floor (SPEC.md
/// section 2), run as `mise run lint:readme` and, to rewrite the snippets, `mise run readme`.
library;

import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/readme_floors.dart';
import 'package:mountaya_tool/src/gates/rules/readme_snippets.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Extracts every ```dart fence of README.md and of each package's README.md, each into a
function of its own, into consumer/pure/lib/readme_snippets.dart where it needs the pure
packages alone and consumer/flutter_app/lib/readme_snippets.dart where it imports Flutter, so
the consumers' analysis and builds compile them against the real packages. A fence that
cannot compile alone is marked on the line above it:

  <!-- dart:skip <reason> -->

It fails where the printed files differ from what the READMEs print; MOUNTAYA_README=write
rewrites them after a deliberate change, and the diff is the review.

It also holds README.md's floors table, headed | Package | Dart | Flutter | iOS | Android |,
the one prose copy of the floors, to the files that state each: every published package in one
row, its Dart and Flutter floors its pubspec's environment, its iOS floor its Swift package's
and its pod's, and its Android floor its Gradle build's minSdk, or a dash where it states none.

  dart run tool/readme_snippets.dart''';

const _rewrite = 'mise run readme';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) {
  final write = Platform.environment['MOUNTAYA_README'] == 'write';
  final documents = [
    'README.md',
    for (final member in workspace.packages) '${member.relativePath}/README.md',
  ];
  final fences = <Fence>[];
  final findings = <Finding>[];
  for (final document in documents) {
    final file = File(p.join(workspace.root, document));
    if (!file.existsSync()) continue;
    try {
      fences.addAll(dartFences(document, file.readAsStringSync()));
    } on FormatException catch (error) {
      findings.add(Finding(document, error.message));
    }
  }
  final targets = {
    'consumer/pure/lib/readme_snippets.dart': [
      for (final fence in fences)
        if (!fence.needsFlutter) fence,
    ],
    'consumer/flutter_app/lib/readme_snippets.dart': [
      for (final fence in fences)
        if (fence.needsFlutter) fence,
    ],
  };
  final notes = <String>[];
  for (final entry in targets.entries) {
    final printed = printSnippets(entry.value, rewrite: _rewrite);
    final file = File(p.join(workspace.root, entry.key));
    final current = file.existsSync() ? file.readAsStringSync() : null;
    if (current == printed) continue;
    if (write) {
      file
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(printed);
      notes.add('rewrote ${entry.key}');
    } else {
      findings.add(
        Finding(
          entry.key,
          current == null
              ? 'is not printed yet: run `$_rewrite`'
              : 'differs from what the READMEs print: run `$_rewrite` and review the diff',
        ),
      );
    }
  }
  final floors = checkReadmeFloors(
    workspace,
    File(p.join(workspace.root, floorsDocument)).readAsStringSync(),
  );
  findings.addAll(floors.findings);
  final skipped = fences.where((fence) => fence.skipped != null).length;
  return GateReport(
    gate: 'lint:readme',
    checked:
        '${fences.length} Dart snippets in ${documents.length} READMEs, $skipped skipped, '
        'printed into ${targets.length} consumers, and the floors of ${floors.held} packages '
        'held to their build files',
    findings: findings,
    notes: notes,
  );
});
