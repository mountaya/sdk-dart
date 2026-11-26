import 'package:analyzer/dart/ast/token.dart';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';
import 'suppression_exemptions.dart';

/// One suppression a comment states: the diagnostic it silences, where.
typedef Suppression = ({String code, int line, bool wholeFile});

/// Every suppression the comments of [source] state, in order.
List<Suppression> suppressionsIn(DartSource source) {
  final found = <Suppression>[];
  final pattern = RegExp(r'^//\s*ignore(_for_file)?\s*:\s*(.*)$');
  Token? token = source.unit.beginToken;
  while (token != null) {
    Token? comment = token.precedingComments;
    while (comment != null) {
      final match = pattern.firstMatch(comment.lexeme.trim());
      if (match != null) {
        final codes = (match[2] ?? '').split(',');
        for (final code in codes) {
          final name = code.trim().split(RegExp(r'\s')).first;
          if (name.isEmpty) continue;
          found.add((
            code: name,
            line: source.lineOf(comment.offset),
            wholeFile: match[1] != null,
          ));
        }
      }
      comment = comment.next;
    }
    if (token.type == TokenType.EOF) break;
    token = token.next;
  }
  return found;
}

/// Counts every suppression in the hand-written Dart of [workspace] and refuses one that
/// [exemptions] does not hold with its sentence, and an exemption no suppression uses.
GateReport checkSuppressions(
  Workspace workspace, {
  Map<String, Map<String, String>> exemptions = suppressionExemptions,
}) {
  final findings = <Finding>[];
  final used = <String>{};
  var total = 0;
  final files = handWrittenDartFiles(workspace);
  for (final file in files) {
    final path = workspace.relative(file);
    for (final suppression in suppressionsIn(DartSource.read(file))) {
      total += 1;
      final sentence = exemptions[path]?[suppression.code];
      if (sentence == null) {
        findings.add(
          Finding(
            path,
            '`// ${suppression.wholeFile ? 'ignore_for_file' : 'ignore'}: ${suppression.code}` has '
            'no sentence in tool/lib/src/gates/rules/suppression_exemptions.dart: fix what it '
            'silences, or write down why the suppression is true',
            line: suppression.line,
          ),
        );
      } else {
        used.add('$path\u0000${suppression.code}');
      }
    }
  }
  final notes = <String>[];
  for (final entry in exemptions.entries) {
    for (final code in entry.value.keys) {
      if (used.contains('${entry.key}\u0000$code')) {
        notes.add('${entry.key}: `$code`: ${entry.value[code]}');
      } else {
        findings.add(
          Finding(
            'tool/lib/src/gates/rules/suppression_exemptions.dart',
            'the exemption for `$code` in ${entry.key} matches no suppression: remove it',
          ),
        );
      }
    }
  }
  return GateReport(
    gate: 'lint:suppressions',
    checked:
        '$total suppressions in ${files.length} hand-written files, ${notes.length} exempt',
    findings: findings,
    notes: notes,
  );
}
