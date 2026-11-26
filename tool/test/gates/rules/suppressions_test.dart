import 'package:mountaya_tool/src/gates/rules/dart_source.dart';
import 'package:mountaya_tool/src/gates/rules/suppressions.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  test('reads every code an ignore comment names, with its line', () {
    final source = DartSource.parse(
      '/a.dart',
      '// ignore_for_file: unused_import, avoid_print\n'
          'import "dart:math";\n'
          'void f() {\n'
          '  // ignore: unused_local_variable\n'
          '  final x = 1;\n'
          '}\n',
    );
    expect(suppressionsIn(source), [
      (code: 'unused_import', line: 1, wholeFile: true),
      (code: 'avoid_print', line: 1, wholeFile: true),
      (code: 'unused_local_variable', line: 4, wholeFile: false),
    ]);
  });

  test('refuses a suppression with no sentence, and an exemption that matches none', () {
    final workspace = fakeWorkspace(
      {'packages/mountaya_geo': purePubspec('mountaya_geo')},
      {
        'packages/mountaya_geo/lib/src/a/rules/a.dart':
            '// ignore: avoid_print\nvoid a() {}',
        'packages/mountaya_geo/lib/src/b/rules/b.dart':
            '// ignore: unused_element\nvoid b() {}',
        'packages/mountaya_geo/lib/src/generated/c.dart':
            '// ignore_for_file: type=lint\n',
      },
    );
    final report = checkSuppressions(
      workspace,
      exemptions: {
        'packages/mountaya_geo/lib/src/b/rules/b.dart': {
          'unused_element': 'a sentence',
        },
        'packages/mountaya_geo/lib/src/gone.dart': {
          'avoid_print': 'a sentence',
        },
      },
    );
    expect(report.checked, startsWith('2 suppressions'));
    expect(
      [for (final finding in report.findings) finding.toString()],
      [
        contains('a/rules/a.dart:1: `// ignore: avoid_print` has no sentence'),
        contains('matches no suppression'),
      ],
    );
    expect(report.notes, [contains('unused_element')]);
  });
}
