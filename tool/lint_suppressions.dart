/// The suppression count of SPEC.md section 7, run as `mise run lint:suppressions`.
library;

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/suppressions.dart';

const _usage = '''
Counts every `// ignore:` and `// ignore_for_file:` in the hand-written Dart of the
repository, and refuses one that tool/lib/src/gates/rules/suppression_exemptions.dart does
not hold with the sentence that makes it true. Printed files carry their own and are left
out.

  dart run tool/lint_suppressions.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, checkSuppressions);
