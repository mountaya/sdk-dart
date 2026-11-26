/// Runs a step in each member of the pub workspace, with the runner the member needs: `dart` for a
/// pure member and `flutter` for one that depends on Flutter (SPEC.md section 2).
///
///     dart run tool/workspace.dart [--only <step>]... [--member <name>]... [--list]
///
/// The members are read from the root `pubspec.yaml`'s `workspace:`, never from a list kept here.
/// Every member runs even where one fails, and the run exits non-zero where any did.
library;

import 'dart:io';

import 'package:args/args.dart';
import 'package:clock/clock.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/member_commands.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/released_changelog.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addMultiOption(
      'only',
      allowed: [for (final step in WorkspaceStep.values) step.name],
      help:
          'The steps to run, in the order given: analyze, test, conformance '
          '(test/conformance/ alone) or publish (pub publish --dry-run in each '
          'published package). Without it, analyze then test.',
    )
    ..addMultiOption('member', help: 'Run in the members named, and no other.')
    ..addFlag(
      'list',
      negatable: false,
      help: 'Print each member and its runner, and run nothing.',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Print this usage.');
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln('${error.message}\n\n${parser.usage}');
    exitCode = 64;
    return;
  }
  if (options.flag('help')) {
    stdout
      ..writeln('Runs a step in each member of the pub workspace.\n')
      ..writeln(
        '  dart run tool/workspace.dart [--only <step>]... [--member <name>]...\n',
      )
      ..writeln(parser.usage);
    return;
  }

  final root = locateWorkspaceRoot();
  if (root == null) {
    stderr.writeln(
      'No pubspec.yaml declaring workspace: at or above ${Directory.current.path}.',
    );
    exitCode = 1;
    return;
  }
  final workspace = readWorkspace(root);
  final named = options.multiOption('member').toSet();
  final unknown = named.difference({
    for (final member in workspace.members) member.name,
  });
  if (unknown.isNotEmpty) {
    stderr.writeln('The workspace has no member named ${unknown.join(', ')}.');
    exitCode = 64;
    return;
  }
  final members = [
    for (final member in workspace.members)
      if (named.isEmpty || named.contains(member.name)) member,
  ];

  if (options.flag('list')) {
    for (final member in members) {
      stdout.writeln(
        '${member.name.padRight(32)} '
        '${(member.usesFlutter ? 'flutter' : 'dart').padRight(7)} ${member.relativePath}',
      );
    }
    return;
  }

  final only = options.multiOption('only');
  final steps = only.isEmpty
      ? const [WorkspaceStep.analyze, WorkspaceStep.test]
      : [for (final name in only) WorkspaceStep.values.byName(name)];

  final failed = <String>[];
  var ran = 0;
  for (final step in steps) {
    for (final member in members) {
      final command = memberCommand(member, step);
      if (command.skipped case final reason?) {
        stdout.writeln('· ${step.name} ${member.name}: skipped, $reason');
        continue;
      }
      ran += 1;
      stdout.writeln('\n▸ ${step.name} ${member.name}: ${command.display}');
      final code = await _run(workspace, command, step);
      if (code != 0) failed.add('${step.name} ${member.name} (exit $code)');
    }
  }

  stdout.writeln('');
  if (failed.isEmpty) {
    stdout.writeln(
      '✓ ${steps.map((step) => step.name).join(', ')}: $ran runs passed.',
    );
  } else {
    stdout.writeln('✗ ${failed.length} of $ran runs failed:');
    for (final failure in failed) {
      stdout.writeln('  $failure');
    }
    exitCode = 1;
  }
}

/// Runs [command], its output streamed through.
///
/// A publish dry run is lent the root's changelog for its length, as the release writes it into the
/// package, its notes moved to the version the package's pubspec names, since pub.dev reads each
/// package's own and no package keeps one between releases (SPEC.md section 10); the copy is
/// removed once the run ends.
Future<int> _run(
  Workspace workspace,
  MemberCommand command,
  WorkspaceStep step,
) async {
  File? lent;
  if (step == WorkspaceStep.publish) {
    final changelog = File(command.member.resolve('CHANGELOG.md'));
    final root = File(p.join(workspace.root, 'CHANGELOG.md'));
    final pubspec = loadYaml(
      File(command.member.resolve('pubspec.yaml')).readAsStringSync(),
    );
    final version = pubspec is YamlMap ? '${pubspec['version']}' : '';
    if (!changelog.existsSync() && root.existsSync()) {
      final today = clock.now().toUtc().toIso8601String().substring(0, 10);
      lent = changelog
        ..writeAsStringSync(
          releasedChangelog(root.readAsStringSync(), version, today),
        );
    }
  }
  try {
    if (step != WorkspaceStep.publish) {
      final process = await Process.start(
        command.executable,
        command.arguments,
        workingDirectory: command.member.directory,
        mode: ProcessStartMode.inheritStdio,
      );
      return await process.exitCode;
    }
    // pub exits 65 on any warning, and warns on every exact pin the release train asks for.
    final result = await Process.run(
      command.executable,
      command.arguments,
      workingDirectory: command.member.directory,
    );
    final output = '${result.stdout}${result.stderr}';
    stdout.write(output);
    if (result.exitCode == 65 && warnsOnExactPinsAlone(output)) {
      stdout.writeln(
        '· pub warns on the exact pins between the packages alone, which the release train '
        'asks for (SPEC.md section 10).',
      );
      return 0;
    }
    return result.exitCode;
  } on ProcessException catch (error) {
    stderr.writeln(
      '${command.executable} could not be started: ${error.message}',
    );
    return 127;
  } finally {
    if (lent != null && lent.existsSync()) lent.deleteSync();
  }
}
