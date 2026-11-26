/// The licence gate of SPEC.md section 10, run as `mise run lint:licence`.
library;

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/licence.dart';
import 'package:path/path.dart' as p;

const _usage = '''
Holds every copy of the licence (LICENSE.txt and LICENCE.fr.txt at the root, LICENSE and
LICENCE.fr.txt in each package) to the bytes ../sdk-typescript ships. Where that checkout
is absent, it checks each copy is present and passes with a note; the release refuses.

  dart run tool/lint_licence.dart''';

Future<void> main(List<String> arguments) => runGate(
  arguments,
  _usage,
  (workspace) => checkLicence(
    workspace,
    typescript: p.normalize(p.join(workspace.root, '..', 'sdk-typescript')),
  ),
);
