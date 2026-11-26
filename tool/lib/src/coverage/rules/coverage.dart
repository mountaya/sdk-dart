import '../../gates/contracts/gate_report.dart';
import '../contracts/declared_api.dart';
import '../contracts/scope.dart';
import 'declares_published_name.dart';

/// One `conformance(id, ...)` call a runner file makes.
typedef Runner = ({String id, String path, int line});

/// Every `conformance('<id>'` call in [text], the file at [path].
///
/// The id is the string literal right after `conformance(`, which is how a runner registers a
/// capability (SPEC.md section 9).
List<Runner> runnersIn(String text, String path) {
  final pattern = RegExp(r'''\bconformance\(\s*(?:'([^'\n]+)'|"([^"\n]+)")''');
  final lines = text.split('\n');
  final found = <Runner>[];
  for (var index = 0; index < lines.length; index += 1) {
    if (lines[index].trimLeft().startsWith('//')) continue;
    for (final match in pattern.allMatches(lines[index])) {
      found.add((id: match[1] ?? match[2] ?? '', path: path, line: index + 1));
    }
  }
  return found;
}

/// The bold openings of the bullets of SPEC.md section 11, each the sentence a scope is held to.
Set<String> scopeSentences(String spec) {
  final start = RegExp(r'^## 11\.', multiLine: true).firstMatch(spec);
  if (start == null) return const {};
  final rest = spec.substring(start.end);
  final end = RegExp(r'^## ', multiLine: true).firstMatch(rest);
  final section = end == null ? rest : rest.substring(0, end.start);
  return {
    for (final match in RegExp(
      r'^- \*\*(.+?)\*\*',
      multiLine: true,
    ).allMatches(section))
      ?match[1],
  };
}

/// Lists every capability of the registry with no runner and no scope, which is the work left
/// (SPEC.md section 9), and refuses a runner for an id the registry does not name, a second
/// runner for one id, a runner for a scoped id, a scope whose sentence SPEC.md section 11 does
/// not hold, a name of the registry's Dart column the API baselines do not declare as spelled,
/// and a Dart column whose `scoped` disagrees with this SDK's scopes.
///
/// [capabilities] is each registry id with its layer; [published] is each id's Dart column of
/// `published` where it is a list of names, and [publishedScoped] the ids where it is `scoped`;
/// [api] is what the baselines under `tool/api/` declare, `null` where none is read; [spec] is
/// SPEC.md's text.
GateReport checkCoverage({
  required Map<String, String> capabilities,
  required List<Runner> runners,
  required String spec,
  Map<String, List<String>> published = const {},
  Set<String> publishedScoped = const {},
  DeclaredApi? api,
  List<Scope> scopes = scopes,
  String registryPath = '../schemas/sdk/registry.yaml',
}) {
  final findings = <Finding>[];
  final sentences = scopeSentences(spec);
  for (final scope in scopes) {
    if (!sentences.contains(scope.sentence)) {
      findings.add(
        Finding(
          'SPEC.md',
          'the scope of ${scope.layer == null ? '`${scope.id}`' : 'the ${scope.layer} layer'} is held '
              'to "${scope.sentence}", which no bullet of section 11 opens with',
        ),
      );
    }
  }
  Scope? scopeOf(String id) {
    final layer = capabilities[id] ?? '';
    for (final scope in scopes) {
      if (scope.covers(id, layer)) return scope;
    }
    return null;
  }

  final byId = <String, List<Runner>>{};
  for (final runner in runners) {
    byId.putIfAbsent(runner.id, () => []).add(runner);
  }
  for (final entry in byId.entries) {
    final id = entry.key;
    final first = entry.value.first;
    if (!capabilities.containsKey(id)) {
      findings.add(
        Finding(
          first.path,
          'runs `$id`, which the registry does not name: it proves a rule the contract does not declare',
          line: first.line,
        ),
      );
    } else if (scopeOf(id) case final scope?) {
      findings.add(
        Finding(
          first.path,
          'runs `$id`, which SPEC.md section 11 scopes ("${scope.sentence}")',
          line: first.line,
        ),
      );
    }
    for (final duplicate in entry.value.skip(1)) {
      findings.add(
        Finding(
          duplicate.path,
          'runs `$id` a second time, beside ${first.path}:${first.line}: one runner per capability',
          line: duplicate.line,
        ),
      );
    }
  }

  var scoped = 0;
  var run = 0;
  final missing = <String>[];
  for (final id in capabilities.keys.toList()..sort()) {
    if (scopeOf(id) != null) {
      scoped += 1;
    } else if (byId.containsKey(id)) {
      run += 1;
    } else {
      missing.add(id);
      findings.add(
        Finding(
          registryPath,
          '`$id` (${capabilities[id]}) has no runner and no scope',
        ),
      );
    }
  }
  var names = 0;
  var undeclared = 0;
  for (final id in published.keys.toList()..sort()) {
    if (scopeOf(id) case final scope?) {
      findings.add(
        Finding(
          registryPath,
          '`$id` writes its `dart` column of `published` as a list, and SPEC.md section 11 '
          'scopes it ("${scope.sentence}"): the column is `scoped`',
        ),
      );
      continue;
    }
    for (final name in published[id] ?? const <String>[]) {
      names += 1;
      if (api != null && declaresPublishedName(api, name)) continue;
      undeclared += 1;
      findings.add(
        Finding(
          registryPath,
          '`$id` publishes `$name` in its `dart` column, which no API baseline under tool/api/ '
          'declares as spelled',
        ),
      );
    }
  }
  for (final id in publishedScoped.toList()..sort()) {
    if (scopeOf(id) != null) continue;
    findings.add(
      Finding(
        registryPath,
        '`$id` writes its `dart` column of `published` `scoped`, and SPEC.md section 11 scopes '
        'no such capability: the column lists the names this SDK publishes for it',
      ),
    );
  }
  final layers = <String, int>{};
  for (final id in missing) {
    final layer = capabilities[id] ?? '?';
    layers[layer] = (layers[layer] ?? 0) + 1;
  }
  return GateReport(
    gate: 'ci:coverage',
    checked:
        '${capabilities.length} capabilities: $run with a runner, $scoped scoped, '
        '${missing.length} with neither; $names published names, $undeclared undeclared',
    findings: findings,
    notes: [
      if (missing.isNotEmpty)
        'left, by layer: ${(layers.keys.toList()..sort()).map((layer) => '$layer ${layers[layer]}').join(', ')}',
    ],
  );
}
