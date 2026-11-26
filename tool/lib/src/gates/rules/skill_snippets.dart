import 'package:path/path.dart' as p;

import '../contracts/gate_report.dart';
import 'readme_snippets.dart';

/// The Dart skill's directory in the `ai` checkout, which the 0.1.0 release writes.
const String dartSkill = 'skills/mountaya-sdk-dart';

/// The `ai` checkout the skill is read from: `MOUNTAYA_AI_DIR` in [environment] where it is set,
/// and otherwise `ai` beside the repository at [root], where CI checks it out.
String aiCheckout(String root, Map<String, String> environment) {
  final named = environment['MOUNTAYA_AI_DIR']?.trim() ?? '';
  return p.normalize(
    named.isNotEmpty ? p.absolute(named) : p.join(root, '..', 'ai'),
  );
}

/// Whether [environment] is CI's: `CI` set to any value, as the rendered Depot job sets it and
/// `scripts/check-disk.sh` reads it.
///
/// A check that tolerates a missing input on a laptop insists under CI.
bool isContinuousIntegration(Map<String, String> environment) =>
    (environment['CI'] ?? '').isNotEmpty;

/// [paths], the skill's Markdown documents relative to its directory, in the order a reader
/// meets them: `SKILL.md` first, then the rest by path.
List<String> skillDocumentOrder(Iterable<String> paths) =>
    paths.toList()..sort((a, b) {
      if (a == b) return 0;
      if (a == 'SKILL.md') return -1;
      if (b == 'SKILL.md') return 1;
      return a.compareTo(b);
    });

/// The Dart fences of [documents], the skill's or any other Markdown a gate compiles, each
/// document's path as the gate prints it mapped to its Markdown, read as the README's are
/// ([dartFences]) in the order [documents] holds them, with a finding for each document whose
/// fences or skip markers do not read.
({List<Fence> fences, List<Finding> findings}) documentFences(
  Map<String, String> documents,
) {
  final fences = <Fence>[];
  final findings = <Finding>[];
  for (final MapEntry(key: document, value: markdown) in documents.entries) {
    try {
      fences.addAll(dartFences(document, markdown));
    } on FormatException catch (error) {
      findings.add(Finding(document, error.message));
    }
  }
  return (fences: fences, findings: findings);
}

/// [pubspec], the text of a committed consumer's `pubspec.yaml`, as a consumer of printed
/// snippets, the skill's or another document's, declares it: named [name], and each path into the
/// repository's `packages/` written from [packages], that directory's absolute path, since such a
/// consumer is built elsewhere.
String snippetConsumerPubspec(
  String pubspec, {
  required String name,
  required String packages,
}) => [
  for (final line in pubspec.split('\n'))
    if (line.startsWith('name:'))
      'name: $name'
    else
      line.replaceAll('../../packages/', '$packages/'),
].join('\n');

/// The library the skill's [fences] are printed as in a consumer of them, which is never
/// committed: written again by every run, so nothing reviews it but the analyzer.
String printSkillSnippets(List<Fence> fences) => printSnippetLibrary(
  fences,
  header: [
    'Printed from the Dart skill, $dartSkill of the ai checkout, by tool/skill_snippets.dart,',
    'for the analyzer alone: never committed, and written again by every run.',
  ],
  documents: 'the Dart skill',
  className: 'SkillSnippets',
);

/// One issue `dart analyze --format=machine` printed in [output], each line
/// `SEVERITY|TYPE|CODE|FILE|LINE|COLUMN|LENGTH|MESSAGE`, as a finding at the document a snippet
/// came from and the line its fence opens on, read off [printed], the library the issue's file
/// holds, by the comment each snippet's function carries; an issue in no snippet, an import
/// among them, is found at [file], the printed library as the gate prints its path.
List<Finding> analyzerFindings(String output, String printed, String file) {
  final marks = <int, ({String document, int line})>{};
  final lines = printed.split('\n');
  final mark = RegExp(r'^  /// (.+), line (\d+)\.$');
  for (var index = 0; index < lines.length; index += 1) {
    if (mark.firstMatch(lines[index]) case final match?) {
      marks[index + 1] = (
        document: match[1] ?? '',
        line: int.parse(match[2] ?? '0'),
      );
    }
  }
  final findings = <Finding>[];
  for (final line in output.split('\n')) {
    final issue = analyzerIssue(line);
    if (issue == null) continue;
    ({String document, int line})? snippet;
    for (final entry in marks.entries) {
      if (entry.key < issue.line) snippet = entry.value;
    }
    findings.add(
      snippet == null
          ? Finding(
              file,
              '${issue.severity} ${issue.code}: ${issue.message}',
              line: issue.line,
            )
          : Finding(
              snippet.document,
              '${issue.severity} ${issue.code} in the snippet opening here: ${issue.message}',
              line: snippet.line,
            ),
    );
  }
  return findings;
}

/// One issue `dart analyze --format=machine` prints on a line of its own.
typedef AnalyzerIssue = ({
  String severity,
  String code,
  String file,
  int line,
  String message,
});

/// The issue [line] of `dart analyze --format=machine` states,
/// `SEVERITY|TYPE|CODE|FILE|LINE|COLUMN|LENGTH|MESSAGE`, its severity and code in lower case and
/// its message whole, a bar in it included; `null` where the line states no issue, as the
/// analyzer's own progress lines do not.
AnalyzerIssue? analyzerIssue(String line) {
  final fields = line.split('|');
  if (fields.length < 8) return null;
  final at = int.tryParse(fields[4]);
  if (at == null) return null;
  return (
    severity: fields[0].toLowerCase(),
    code: fields[2].toLowerCase(),
    file: fields[3],
    line: at,
    message: fields.sublist(7).join('|').trim(),
  );
}

/// One kind of floor the skill states, a column of the README's floors table: its [column], the
/// [forms] a sentence states it in, each capturing the figure, its words apart by any white space
/// so a sentence reflowed across lines still states it, how a figure the build files state reads
/// as the table writes it, [figureOf], and how a finding asks for it, [example].
typedef SkillFloorKind = ({
  String column,
  List<RegExp> forms,
  String Function(String stated) figureOf,
  String Function(String figure) example,
});

/// The floors the skill states, each as a sentence the build files hold it to (SPEC.md section
/// 10): the Dart releases the packages admit first, the Flutter release the plugins do, the iOS
/// release each plugin builds for and the Android API level it runs from.
final List<SkillFloorKind> skillFloorKinds = [
  (
    column: 'Dart',
    forms: [RegExp(r'\bDart\s+(\d+(?:\.\d+)+)\s+or\s+newer\b')],
    figureOf: (stated) => stated,
    example: (figure) => 'Dart $figure or newer',
  ),
  (
    column: 'Flutter',
    forms: [RegExp(r'\bFlutter\s+(\d+(?:\.\d+)+)\s+or\s+newer\b')],
    figureOf: (stated) => stated,
    example: (figure) => 'Flutter $figure or newer',
  ),
  (
    column: 'iOS',
    forms: [RegExp(r'\biOS\s+(\d+(?:\.\d+)*)\s+or\s+newer\b')],
    figureOf: (stated) => stated,
    example: (figure) => 'iOS $figure or newer',
  ),
  (
    column: 'Android',
    forms: [
      RegExp(r'\bAPI\s+level\s+(\d+)\s+or\s+(?:newer|higher)\b'),
      RegExp(r'\bminSdk\s*=?\s*(\d+)\b'),
    ],
    figureOf: (stated) => 'API level $stated',
    example: (figure) => '$figure or newer',
  ),
];

/// [figure] with the trailing zero releases a version may leave out dropped, so `14.0` and `14`,
/// or `3.10.0` and `3.10`, name one release.
String _release(String figure) {
  final parts = figure.split('.');
  while (parts.length > 1 && parts.last == '0') {
    parts.removeLast();
  }
  return parts.join('.');
}

/// Holds the floors the skill's [documents] state, each document's path as the gate prints it
/// mapped to its Markdown, to [floors], what the packages' pubspecs and build files state, by the
/// column of [skillFloorKinds] each is under, each floor mapped to the files that state it: a
/// sentence stating a floor no package states is a finding where it stands, and a floor some
/// package states that no sentence states is a finding at the skill's [entry], as Swift's and
/// Kotlin's skill gates hold theirs.
List<Finding> skillFloorFindings(
  Map<String, String> documents,
  Map<String, Map<String, List<String>>> floors, {
  required String entry,
}) {
  final findings = <Finding>[];
  for (final kind in skillFloorKinds) {
    final held = floors[kind.column] ?? const <String, List<String>>{};
    final releases = {for (final figure in held.keys) _release(figure)};
    final stated = <String>{};
    for (final MapEntry(key: path, value: text) in documents.entries) {
      for (final form in kind.forms) {
        for (final match in form.allMatches(text)) {
          final figure = kind.figureOf(match.group(1) ?? '');
          final words = (match.group(0) ?? '').replaceAll(RegExp(r'\s+'), ' ');
          final line =
              '\n'.allMatches(text.substring(0, match.start)).length + 1;
          stated.add(_release(figure));
          if (releases.contains(_release(figure))) continue;
          findings.add(
            Finding(
              path,
              '`$words` states $figure as the ${kind.column} floor, and the packages\' files state '
              '${held.isEmpty ? 'none' : held.keys.join(' and ')}',
              line: line,
            ),
          );
        }
      }
    }
    for (final MapEntry(key: figure, value: sources) in held.entries) {
      if (stated.contains(_release(figure))) continue;
      findings.add(
        Finding(
          entry,
          'the skill states nowhere the ${kind.column} floor $figure, which '
          '${sources.join(' and ')} ${sources.length == 1 ? 'states' : 'state'}: write it as '
          '`${kind.example(figure)}`',
        ),
      );
    }
  }
  return findings;
}

/// The lints of a committed consumer's analysis options that hold a call site to `const`, which
/// the skill's snippets are not held to: how a snippet spells a constructor, const or not, is the
/// skill's prose, which its own repository holds.
const Set<String> constLints = {
  'prefer_const_constructors',
  'prefer_const_literals_to_create_immutables',
};

/// [options], an analysis options file, with each rule of [constLints] left out of its list.
String withoutConstLints(String options) => [
  for (final line in options.split('\n'))
    if (!constLints.contains(line.trim().replaceFirst(RegExp(r'^- '), '')))
      line,
].join('\n');
