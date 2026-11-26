/// The hot-path budget gate of SPEC.md section 7, run as `mise run lint:hot-paths`: every hot
/// path the contract lists for Dart keeps a live budget test.
library;

import 'dart:io';

import 'package:mountaya_tool/src/conformance/contracts/contract_checkout.dart';
import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/hot_path_budgets.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Reads the hot paths the contract's sdk/hot-paths.yaml lists for dart, from the schemas
checkout beside this one or MOUNTAYA_SCHEMAS_DIR, and every *_test.dart under each workspace
member's test/ and integration_test/ and each consumer's, parsed rather than matched as text.
A budget test is a `test` or `testWidgets` titled `hot-path budget <id>:` that passes the
top-level `const <id>Budget` its file declares, lowerCamelCase (`profileCursorBudget`), to the
matcher of an `expect`. It fails on a listed hot path with no live budget test, on a budget
test naming a hot path not listed for dart, on one that asserts nothing against its constant,
on one whose file declares no such constant, and on one a `skip:` or a library's `@Skip`
switches off. MOUNTAYA_REQUIRE_SCHEMAS refuses an absent checkout.

  dart run tool/lint_hot_paths.dart''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) {
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    return checkHotPathBudgets(
      workspace,
      listed: null,
      absent: ContractCheckout.isRequired
          ? const Finding(
              '../schemas',
              'the schemas checkout is absent and MOUNTAYA_REQUIRE_SCHEMAS requires it: set '
                  'MOUNTAYA_SCHEMAS_DIR or check it out beside',
            )
          : null,
    );
  }
  final file = File(p.join(checkout.sdk, 'hot-paths.yaml'));
  // A checkout beside this repository is shown as `../schemas`, and one elsewhere by its path.
  final shown = p.isWithin(p.dirname(workspace.root), file.path)
      ? workspace.relative(file.path)
      : file.path;
  if (!file.existsSync()) {
    return checkHotPathBudgets(
      workspace,
      listed: null,
      contract: shown,
      absent: Finding(
        shown,
        'is missing: the contract lists the hot paths each SDK budgets there',
      ),
    );
  }
  final List<HotPath> listed;
  try {
    listed = readHotPaths(file.readAsStringSync());
  } on FormatException catch (error) {
    return checkHotPathBudgets(
      workspace,
      listed: null,
      contract: shown,
      absent: Finding(shown, error.message),
    );
  }
  return checkHotPathBudgets(workspace, listed: listed, contract: shown);
});
