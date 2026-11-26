/// The Dart fences of any Markdown documents named on the command line, compiled against the real
/// packages as the README's and the skill's are (SPEC.md section 10), run as
/// `mise run snippets -- <file.md> [...]`.
library;

import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/engines/snippet_consumer.dart';
import 'package:mountaya_tool/src/gates/rules/doc_snippets.dart';
import 'package:mountaya_tool/src/gates/rules/readme_snippets.dart';
import 'package:mountaya_tool/src/gates/rules/skill_snippets.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:path/path.dart' as p;

const _gate = 'snippets';

const _usage = '''
Compiles every ```dart fence of the Markdown documents it is given, wherever each fence stands,
inside a Markdoc tag or not, read as the README's fences are, against the real packages. Each
is printed into a consumer built under build/doc_snippets/ and never committed: the pure
packages' consumer where a fence needs them alone and the Flutter app's where it imports
Flutter, each resolved as its committed twin under consumer/ is, then `dart analyze
--fatal-infos` over each.

A fence of statements is printed into a function of its own. A fence that declares what no
function can, a class or a program's `main`, or that holds top-level declarations alone, is
printed as a file of its own, as written, and one that imports package:test,
package:flutter_test or package:fake_async under the consumer's test/. A fence that cannot
compile alone is marked on the line directly above it:

  <!-- dart:skip <reason> -->

It names no document of its own: each comes from the command line, a relative path read from
the directory mise was run in. It prints how many fences it compiled and skipped, and fails
naming the document and line of each fence the analyzer refuses.

  mise run snippets -- <file.md> [...]
  dart run tool/doc_snippets.dart <file.md> [...]''';

Future<void> main(List<String> arguments) async {
  final help = arguments.contains('--help') || arguments.contains('-h');
  final options = [
    for (final argument in arguments)
      if (argument.startsWith('-') && argument != '--help' && argument != '-h')
        argument,
  ];
  final documents = [
    for (final argument in arguments)
      if (!argument.startsWith('-')) argument,
  ];
  if (!help && (options.isNotEmpty || documents.isEmpty)) {
    stderr.writeln(
      options.isNotEmpty
          ? 'snippets: no option ${options.join(', ')}\n\n$_usage'
          : 'snippets: name the Markdown documents to compile\n\n$_usage',
    );
    exitCode = 64;
    return;
  }
  await runGate(arguments, _usage, (workspace) => _check(workspace, documents));
}

Future<GateReport> _check(Workspace workspace, List<String> documents) async {
  // mise runs a task from the repository's root, so a relative path is read from the directory it
  // was run in, which it names.
  final base =
      Platform.environment['MISE_ORIGINAL_CWD'] ?? Directory.current.path;
  final findings = <Finding>[];
  final texts = <String, String>{};
  final read = <String>{};
  for (final document in documents) {
    final absolute = p.normalize(
      p.isAbsolute(document) ? document : p.join(base, document),
    );
    if (!read.add(absolute)) continue;
    final file = File(absolute);
    if (!file.existsSync()) {
      findings.add(
        Finding(document, 'is no file: name each document by its path'),
      );
      continue;
    }
    texts[document] = file.readAsStringSync();
  }
  final (:fences, findings: unread) = documentFences(texts);
  findings.addAll(unread);
  final consumers = {
    'pure': [
      for (final fence in fences)
        if (fence.skipped == null && !fence.needsFlutter) fence,
    ],
    'flutter_app': [
      for (final fence in fences)
        if (fence.skipped == null && fence.needsFlutter) fence,
    ],
  };
  var compiledIn = 0;
  for (final MapEntry(key: twin, value: compiled) in consumers.entries) {
    if (compiled.isEmpty) continue;
    compiledIn += 1;
    findings.addAll(await _compile(workspace, twin, compiled));
  }
  final skipped = [
    for (final fence in fences)
      if (fence.skipped case final reason?)
        '${fence.document}:${fence.line} is skipped: $reason',
  ];
  final empty = [
    for (final document in texts.keys)
      if (!fences.any((fence) => fence.document == document))
        '$document holds no Dart fence',
  ];
  return GateReport(
    gate: _gate,
    checked:
        '${fences.length} Dart fences in ${texts.length} documents, '
        '${fences.length - skipped.length} compiled in $compiledIn consumers under '
        'build/doc_snippets/, ${skipped.length} skipped',
    findings: findings,
    notes: [...skipped, ...empty],
  );
}

/// Prints [compiled] into the consumer of the documents' snippets that mirrors `consumer/[twin]`,
/// resolves it and analyses it, and answers what the analyzer refused, each at the document and
/// line of its fence.
Future<List<Finding>> _compile(
  Workspace workspace,
  String twin,
  List<Fence> compiled,
) {
  final directory = p.join(workspace.root, 'build', 'doc_snippets', twin);
  final shown = workspace.relative(directory);
  final sources = <String, String>{};
  final files = <String, Fence>{};
  for (final tests in const [false, true]) {
    final statements = [
      for (final fence in compiled)
        if (!isLibraryFence(fence) && isTestFence(fence) == tests) fence,
    ];
    if (statements.isNotEmpty) {
      sources[statementsPath(tests: tests)] = printDocSnippets(statements);
    }
  }
  var index = 0;
  for (final fence in compiled) {
    if (!isLibraryFence(fence)) continue;
    index += 1;
    final path = fenceFilePath(fence, index);
    sources[path] = printFenceFile(fence);
    files[path] = fence;
  }
  return compileSnippetConsumer(
    workspace,
    twin: twin,
    directory: directory,
    name: 'mountaya_doc_snippets_${twin.replaceAll('_app', '')}',
    sources: sources,
    shown: shown,
    findingsOf: (output) => [
      for (final MapEntry(key: file, value: lines) in analyzerLinesByFile(
        output,
      ).entries)
        ...switch ((files[file], sources[file])) {
          (final fence?, _) => fenceFileFindings(lines, fence),
          (null, final printed?) => analyzerFindings(
            lines.join('\n'),
            printed,
            '$shown/$file',
          ),
          // An issue in no file printed here, the consumer's pubspec or its analysis options.
          (null, null) => [
            for (final line in lines)
              if (analyzerIssue(line) case final issue?)
                Finding(
                  workspace.relative(issue.file),
                  '${issue.severity} ${issue.code}: ${issue.message}',
                  line: issue.line,
                ),
          ],
        },
    ],
  );
}
