import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:test/test.dart';

void main() {
  test('a report sorts its findings and says whether the gate passes', () {
    final report = GateReport(
      gate: 'lint:x',
      checked: '2 files checked',
      findings: const [
        Finding('b.dart', 'second', line: 3),
        Finding('a.dart', 'first'),
      ],
      notes: const ['a note'],
    );
    expect(report.passes, isFalse);
    expect(
      report.text,
      'lint:x: 2 files checked\n'
      '  · a note\n'
      '  ✗ a.dart: first\n'
      '  ✗ b.dart:3: second\n'
      '✗ lint:x fails: 2 findings.\n',
    );
    expect(
      GateReport(gate: 'lint:x', checked: 'nothing').text,
      endsWith('✓ lint:x passes.\n'),
    );
  });
}
