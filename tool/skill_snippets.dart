/// The Dart skill's snippets, compiled against the real packages as the README's are (SPEC.md
/// section 10), run as `mise run lint:skills`.
library;

import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/engines/snippet_consumer.dart';
import 'package:mountaya_tool/src/gates/rules/readme_floors.dart';
import 'package:mountaya_tool/src/gates/rules/readme_snippets.dart';
import 'package:mountaya_tool/src/gates/rules/skill_snippets.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:path/path.dart' as p;

const _gate = 'lint:skills';

const _usage = '''
Compiles every ```dart fence of the Dart skill in the ai checkout beside this one,
../ai/skills/mountaya-sdk-dart/**/*.md, read as the README's fences are: each into a function
of its own, printed into a consumer built under build/skill_snippets/ and never committed, the
pure packages' consumer where a fence needs them alone and the Flutter app's where it imports
Flutter, each resolved as its committed twin under consumer/ is, then `dart analyze
--fatal-infos` over each. A fence that cannot compile alone is marked on the line above it:

  <!-- dart:skip <reason> -->

MOUNTAYA_AI_DIR names another ai checkout, a draft of the skill's among them. A missing
checkout is a note on a laptop and a failure under CI (CI set), which checks ../ai out at the
commit siblings.lock pins. A checkout that holds no Dart skill fails, as does a skill with no
SKILL.md or no snippet the consumers compile, and every floor the skill states is held to the
pubspecs and the plugins' build files: the Dart, Flutter, iOS and Android floors, each stated as
`Dart <x> or newer`, `Flutter <x> or newer`, `iOS <x> or newer` or `API level <n> or newer`, and
each floor a package states stated somewhere.

  dart run tool/skill_snippets.dart''';

Future<void> main(List<String> arguments) => runGate(arguments, _usage, (
  workspace,
) async {
  final ai = aiCheckout(workspace.root, Platform.environment);
  // A checkout beside this repository is shown as `../ai`, and one elsewhere by its path.
  final shownAi = p.isWithin(p.dirname(workspace.root), ai)
      ? workspace.relative(ai)
      : ai;
  if (!Directory(ai).existsSync()) {
    final ci = isContinuousIntegration(Platform.environment);
    final absent = '$shownAi is not checked out';
    return GateReport(
      gate: _gate,
      checked: '0 checked: $absent',
      findings: [
        if (ci)
          Finding(
            shownAi,
            '$absent, and CI compiles the Dart skill\'s snippets from it: '
            '`sh .agents/siblings checkout` fetches it at its pin',
          ),
      ],
      notes: [
        if (!ci) '$absent, so no skill is compiled here; CI insists on it',
      ],
    );
  }
  final skill = Directory(p.join(ai, dartSkill));
  if (!skill.existsSync()) {
    // A checkout beside this one holds the skill once the ai repository writes it, and a gate that
    // passed on its absence would let the skill and this SDK drift apart unseen.
    return GateReport(
      gate: _gate,
      checked: '0 checked: $shownAi holds no $dartSkill',
      findings: [
        Finding(
          '$shownAi/$dartSkill',
          'is missing: the ai repository holds the Dart skill whose snippets this gate compiles, '
              'and a checkout without it compiles none',
        ),
      ],
    );
  }
  final paths = skillDocumentOrder([
    for (final entity in skill.listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.md'))
        p.posix.joinAll(p.split(p.relative(entity.path, from: skill.path))),
  ]);
  final documents = {
    for (final path in paths)
      '$shownAi/$dartSkill/$path': File(p.join(skill.path, path))
          .readAsStringSync(),
  };
  final entry = '$shownAi/$dartSkill/SKILL.md';
  final (:fences, :findings) = documentFences(documents);
  if (!paths.contains('SKILL.md')) {
    findings.add(
      Finding(
        entry,
        'is missing: a skill opens on SKILL.md, the document an agent reads first',
      ),
    );
  }
  if (fences.every((fence) => fence.skipped != null)) {
    findings.add(
      Finding(
        '$shownAi/$dartSkill',
        'holds no Dart snippet the consumers compile: a skill an agent copies from shows its code '
            'in ```dart fences',
      ),
    );
  }
  final floors = <String, Map<String, List<String>>>{};
  for (final member in workspace.packages) {
    try {
      for (final (index, floor) in floorsOf(workspace, member).indexed) {
        if (floor.value == noFloor) continue;
        floors
            .putIfAbsent(floorsColumns[index + 1], () => {})
            .putIfAbsent(floor.value, () => [])
            .addAll(floor.sources);
      }
    } on FormatException catch (error) {
      findings.add(
        Finding(workspace.relative(member.directory), error.message),
      );
    }
  }
  findings.addAll(skillFloorFindings(documents, floors, entry: entry));
  final consumers = {
    'pure': [
      for (final fence in fences)
        if (!fence.needsFlutter) fence,
    ],
    'flutter_app': [
      for (final fence in fences)
        if (fence.needsFlutter) fence,
    ],
  };
  var compiledIn = 0;
  for (final MapEntry(key: name, value: group) in consumers.entries) {
    if (group.every((fence) => fence.skipped != null)) continue;
    compiledIn += 1;
    findings.addAll(await _compile(workspace, name, group));
  }
  final skipped = fences.where((fence) => fence.skipped != null).length;
  return GateReport(
    gate: _gate,
    checked:
        '${fences.length} Dart snippets in ${paths.length} skill documents, $skipped '
        'skipped, compiled in $compiledIn consumers, and its floors held to the packages\'',
    findings: findings,
  );
});

/// Prints [fences] into the consumer of the skill's snippets that mirrors `consumer/[name]`,
/// resolves it and analyses it, and answers what the analyzer refused.
Future<List<Finding>> _compile(
  Workspace workspace,
  String name,
  List<Fence> fences,
) {
  final directory = p.join(workspace.root, 'build', 'skill_snippets', name);
  final library = p.join(directory, 'lib', 'skill_snippets.dart');
  final printed = printSkillSnippets(fences);
  final shown = workspace.relative(library);
  return compileSnippetConsumer(
    workspace,
    twin: name,
    directory: directory,
    name: 'mountaya_skill_snippets_${name.replaceAll('_app', '')}',
    sources: {'lib/skill_snippets.dart': printed},
    shown: shown,
    findingsOf: (output) => analyzerFindings(output, printed, shown),
    // How a snippet spells a constructor, const or not, is the skill's prose, which its own
    // repository holds, so the const lints the committed app holds its own snippets to are left
    // out of the copy.
    options: withoutConstLints,
  );
}
