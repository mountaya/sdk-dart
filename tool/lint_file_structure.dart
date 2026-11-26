/// The layout law of SPEC.md section 6, run once at the repository's root as
/// `mise run lint:structure`.
library;

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/rules/file_structure.dart';

const _usage = '''
Checks the layout law of SPEC.md section 6 in every published package of the workspace:
the kinds each package may use, a topic's own library beside its kinds, snake_case files
named after their primary declaration, `part` for the closed families alone, no empty
directory, the public libraries directly under lib/, and every test outside
test/conformance/ at its library's mirrored path. The printer's lib/src/generated/ and
Pigeon's output are outside the law.

  dart run tool/lint_file_structure.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, checkFileStructure);
