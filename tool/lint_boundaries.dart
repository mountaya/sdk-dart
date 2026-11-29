/// The boundary scans of SPEC.md section 7, run as `mise run lint:boundaries`.
library;

import 'package:mountaya_tool/src/conformance/contracts/contract_checkout.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/contract_reader.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/engines/rule_types.dart';
import 'package:mountaya_tool/src/gates/rules/boundaries.dart';
import 'package:mountaya_tool/src/gates/rules/published_names.dart';

const _usage = '''
Scans every published package against the boundary table of SPEC.md section 7: what each
package's libraries import and name, the dependencies its pubspec declares, the environment
read outside seams/, dart:ffi anywhere, the negative gate (no capability id outside the map
layer in a Flutter package), the plugins' native sides, and a Flutter package's rule that
names no Flutter or maplibre_gl type, and a date written for a reader anywhere but its one
home, in a package, an example or a consumer. The capability ids and the fixtures'
constants are read from the schemas checkout; MOUNTAYA_REQUIRE_SCHEMAS refuses its absence.

  dart run tool/lint_boundaries.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, (workspace) async {
      final contract = ContractReader.locate();
      final report = checkBoundaries(
        workspace,
        BoundaryContext(
          published: {
            for (final member in workspace.packages)
              member.name: PublishedNames.read(member.name, member.directory),
          },
          capabilities: contract.capabilities,
          publicCapabilities: contract.publicCapabilities,
          fixtureConstants: {
            for (final constants in contract.fixtureConstants)
              ...distinctiveConstants(constants),
          },
          rendererTypedRules: await rendererTypedRules(workspace),
        ),
      );
      if (contract.checkout == null && ContractCheckout.isRequired) {
        return GateReport(
          gate: report.gate,
          checked: report.checked,
          findings: [
            ...report.findings,
            const Finding(
              '../schemas',
              'the schemas checkout is absent and MOUNTAYA_REQUIRE_SCHEMAS requires it: set '
                  'MOUNTAYA_SCHEMAS_DIR or check it out beside',
            ),
          ],
          notes: report.notes,
        );
      }
      return report;
    });
