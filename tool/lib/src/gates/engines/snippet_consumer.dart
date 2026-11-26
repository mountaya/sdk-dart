import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../contracts/gate_report.dart';
import '../rules/skill_snippets.dart';

/// Builds a consumer of printed snippets at [directory], under the repository's `build/` and never
/// committed, as the committed consumer `consumer/[twin]` is built: its pubspec renamed [name],
/// each path into `packages/` written absolute ([snippetConsumerPubspec]), and its analysis
/// options, passed through [options] where it is given. It writes [sources], each a path relative
/// to [directory] mapped to the text printed there, after deleting the `lib/` and `test/` a run
/// before left, resolves the consumer with the runner its twin takes, `dart` for `pure` and
/// `flutter` for any other, and analyses `lib/` and `test/` with `dart analyze --fatal-infos`.
///
/// Answers what refused it: a resolution that failed, found at [shown], the consumer as a gate
/// prints it; and otherwise each issue the analyzer printed, as [findingsOf] reads its
/// `--format=machine` output, or one finding at [shown] where it read none.
Future<List<Finding>> compileSnippetConsumer(
  Workspace workspace, {
  required String twin,
  required String directory,
  required String name,
  required Map<String, String> sources,
  required String shown,
  required List<Finding> Function(String output) findingsOf,
  String Function(String options)? options,
}) async {
  final committed = p.join(workspace.root, 'consumer', twin);
  for (final printed in const ['lib', 'test']) {
    final stale = Directory(p.join(directory, printed));
    if (stale.existsSync()) stale.deleteSync(recursive: true);
  }
  Directory(directory).createSync(recursive: true);
  File(p.join(directory, 'pubspec.yaml')).writeAsStringSync(
    snippetConsumerPubspec(
      File(p.join(committed, 'pubspec.yaml')).readAsStringSync(),
      name: name,
      packages: p.join(workspace.root, 'packages'),
    ),
  );
  final committedOptions = File(p.join(committed, 'analysis_options.yaml'))
      .readAsStringSync();
  File(p.join(directory, 'analysis_options.yaml')).writeAsStringSync(
    options == null ? committedOptions : options(committedOptions),
  );
  for (final MapEntry(key: path, value: text) in sources.entries) {
    final file = File(p.join(directory, path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(text);
  }
  final shownDirectory = workspace.relative(directory);

  final resolver = twin == 'pure' ? 'dart' : 'flutter';
  stdout.writeln('▸ $resolver pub get, in $shownDirectory');
  final resolved = await Process.run(
    resolver,
    const ['pub', 'get'],
    workingDirectory: directory,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (resolved.exitCode != 0) {
    return [
      Finding(
        shown,
        'its consumer does not resolve ($resolver pub get exited ${resolved.exitCode}): '
        '${_tail('${resolved.stderr}${resolved.stdout}')}',
      ),
    ];
  }
  final analysed = [
    for (final printed in const ['lib', 'test'])
      if (Directory(p.join(directory, printed)).existsSync()) printed,
  ];
  stdout.writeln('▸ dart analyze --fatal-infos, in $shownDirectory');
  final analysis = await Process.run(
    'dart',
    ['analyze', '--fatal-infos', '--format=machine', ...analysed],
    workingDirectory: directory,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (analysis.exitCode == 0) return const [];
  final findings = findingsOf('${analysis.stdout}\n${analysis.stderr}');
  return findings.isNotEmpty
      ? findings
      : [
          Finding(
            shown,
            'dart analyze exited ${analysis.exitCode}: '
            '${_tail('${analysis.stderr}${analysis.stdout}')}',
          ),
        ];
}

/// The last lines of [output], which say why a command failed.
String _tail(String output) {
  final lines = const LineSplitter()
      .convert(output)
      .where((line) => line.trim().isNotEmpty)
      .toList();
  return lines.skip(lines.length > 8 ? lines.length - 8 : 0).join(' / ');
}
