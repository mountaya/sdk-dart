/// The resolution walk of SPEC.md section 7, run as `mise run lint:resolution`: the half of the
/// boundary that cannot be skipped.
library;

import 'dart:convert';
import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/resolution.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Walks the graph `dart pub deps --json` reports at the root: no path to Flutter from
mountaya_client, mountaya_geo or mountaya_admin, no path to maplibre_gl from anything but
mountaya_elements_flutter, no edge from the elements package to the navigation plugin, and no
path to the admin unit, mountaya_admin, from another package. Then reads
consumer/pure/pubspec.lock, the pure packages' own resolution, which `mise run test:pure` writes
with the Dart SDK alone, for any package of the Flutter SDK and for each pure package.

  dart run tool/lint_resolution.dart''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) async {
  final result = await Process.run('dart', const [
    'pub',
    'deps',
    '--json',
  ], workingDirectory: workspace.root);
  if (result.exitCode != 0) {
    return GateReport(
      gate: 'lint:resolution',
      checked: 'nothing: `dart pub deps --json` failed',
      findings: [
        Finding(
          'pubspec.yaml',
          'dart pub deps --json failed: ${'${result.stderr}'.trim()}',
        ),
      ],
    );
  }
  final output = '${result.stdout}';
  final deps =
      jsonDecode(output.substring(output.indexOf('{'))) as Map<String, Object?>;
  final lock = File(p.join(workspace.root, 'consumer', 'pure', 'pubspec.lock'));
  return checkResolution(
    deps: deps,
    pureLock: lock.existsSync() ? lock.readAsStringSync() : null,
  );
});
