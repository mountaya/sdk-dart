/// The capability coverage gate of SPEC.md section 9, run as `mise run ci:coverage`: every
/// capability of the registry with no runner and no scope sentence, which is the work left.
library;

import 'dart:io';

import 'package:mountaya_tool/src/coverage/rules/coverage.dart';
import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/contract_reader.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/workspace/rules/source_files.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Lists every capability of the contract's sdk/registry.yaml with no runner and no scope. A
runner is a `conformance('<id>'` call under a package's test/conformance/; a scope is the
studio layer or transport.browser.secret-key, each held to the bold opening of its bullet in
SPEC.md section 11. It also refuses a runner for an id the registry does not name, a second
runner for one id, and a runner for a scoped id; every name the `dart` column of `published`
lists for a capability it does not scope that no API baseline under tool/api/ declares exactly
as spelled (SPEC.md section 5); and a `dart` column whose `scoped` disagrees with the scopes of
SPEC.md section 11. It exits non-zero while the list is not empty.

  dart run tool/coverage.dart''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) {
  final contract = ContractReader.locate();
  final capabilities = contract.capabilities;
  if (capabilities == null) {
    return GateReport(
      gate: 'ci:coverage',
      checked: 'nothing: the schemas checkout is absent',
      findings: const [
        Finding(
          '../schemas',
          'no registry to cover: set MOUNTAYA_SCHEMAS_DIR or check schemas out beside',
        ),
      ],
    );
  }
  final runners = [
    for (final member in workspace.packages)
      for (final file in filesUnder(
        member.resolve(p.join('test', 'conformance')),
      ))
        ...runnersIn(File(file).readAsStringSync(), workspace.relative(file)),
  ];
  final baselines = [
    for (final member in workspace.packages)
      if (File(p.join(workspace.root, 'tool', 'api', '${member.name}.txt'))
          case final file when file.existsSync())
        file.readAsStringSync(),
  ];
  return checkCoverage(
    capabilities: capabilities,
    runners: runners,
    spec: File(p.join(workspace.root, 'SPEC.md')).readAsStringSync(),
    published: contract.published ?? const {},
    publishedScoped: contract.publishedScoped,
    api: baselines.isEmpty ? null : readDeclaredApi(baselines),
  );
});
