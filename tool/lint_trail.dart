/// The scenario gate of SPEC.md section 7, run as `mise run lint:trail`: Trail, the sample app
/// under examples/, held to the contract's sdk/trail.yaml.
library;

import 'dart:io';

import 'package:mountaya_tool/src/conformance/contracts/contract_checkout.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/trail_scenario.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Reads the scenario the contract's sdk/trail.yaml describes, from the schemas checkout beside
this one or MOUNTAYA_SCHEMAS_DIR, and holds the examples to it: every step it lists for dart
marked by a `// trail: <id>` comment under examples/trail or examples/trail_session, in their
Dart, Swift or Kotlin, and every such comment naming a step it lists; no value shaped as a key
or a session token in either shape sdk/SPEC.md gives one, a credential's prefix and 32
lowercase hex characters (its §1) or `sess_`, a payload of unpadded base64url JSON, a `.` and a
signature (its studio section), in any file under examples/ git commits, your own .env
settings and the builds' output never read;
examples/trail/assets/itinerary.json the contract's sdk/trail/itinerary.json byte for byte; and
examples/LICENSE present. MOUNTAYA_REQUIRE_SCHEMAS refuses an absent checkout.

  dart run tool/lint_trail.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, (workspace) {
      final checkout = ContractCheckout.locate();
      if (checkout == null) {
        return checkTrailScenario(
          workspace,
          scenario: null,
          demoItinerary: null,
          absent: ContractCheckout.isRequired
              ? const Finding(
                  '../schemas',
                  'the schemas checkout is absent and MOUNTAYA_REQUIRE_SCHEMAS requires it: set '
                      'MOUNTAYA_SCHEMAS_DIR or check it out beside',
                )
              : null,
        );
      }
      final file = File(p.join(checkout.sdk, 'trail.yaml'));
      // A checkout beside this repository is shown as `../schemas`, and one elsewhere by its path.
      final shown = p.isWithin(p.dirname(workspace.root), file.path)
          ? workspace.relative(file.path)
          : file.path;
      if (!file.existsSync()) {
        return checkTrailScenario(
          workspace,
          scenario: null,
          demoItinerary: null,
          contract: shown,
          absent: Finding(
            shown,
            'is missing: the contract describes Trail, the sample app every native SDK ships, there',
          ),
        );
      }
      final TrailScenario scenario;
      try {
        scenario = readTrailScenario(file.readAsStringSync());
      } on FormatException catch (error) {
        return checkTrailScenario(
          workspace,
          scenario: null,
          demoItinerary: null,
          contract: shown,
          absent: Finding(shown, error.message),
        );
      }
      final demo = File(p.join(checkout.sdk, 'trail', 'itinerary.json'));
      return checkTrailScenario(
        workspace,
        scenario: scenario,
        demoItinerary: demo.existsSync() ? demo.readAsBytesSync() : null,
        contract: shown,
      );
    });
