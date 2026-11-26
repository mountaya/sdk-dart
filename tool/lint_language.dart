/// The language gate of SPEC.md section 7, run as `mise run lint:language`: what the analyzer
/// does not refuse, a gate does.
library;

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/language.dart';

const _usage = '''
Reads every hand-written Dart file of the repository, tests, tools and consumers included,
for what no analyzer lint refuses: a `!` null assertion, `late` on a field that is not
final, `print`, `debugPrint`, and dart:developer's `log`. Printed files are left out. It
also fails a package whose analysis_options.yaml drops `public_member_api_docs`, which the
analyzer would otherwise stop holding without a word.

  dart run tool/lint_language.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, checkLanguage);
