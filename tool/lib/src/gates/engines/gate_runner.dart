import 'dart:async';
import 'dart:io';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/read_workspace.dart';
import '../contracts/gate_report.dart';

/// Runs one gate from its entry point: finds the workspace, answers `--help` with [usage],
/// prints the report and sets the exit code, non-zero on a finding.
Future<void> runGate(
  List<String> arguments,
  String usage,
  FutureOr<GateReport> Function(Workspace workspace) check,
) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    stdout.writeln(usage);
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
  final report = await check(readWorkspace(root));
  stdout.write(report.text);
  if (!report.passes) exitCode = 1;
}
