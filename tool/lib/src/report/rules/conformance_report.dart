import 'dart:convert';

import '../../coverage/contracts/declared_api.dart';
import '../../coverage/contracts/scope.dart';
import '../../coverage/rules/declares_published_name.dart';

/// The separator between a capability's id and its case in a conformance test's name.
const String caseSeparator = ' · ';

/// Reads the events `dart test --reporter json` and `flutter test --machine` print, one JSON
/// object a line, into each capability's case results: `true` for a case that passed, `false`
/// for one that failed, errored or was skipped.
///
/// A test whose name is not `"<id> · <case>"` is no conformance case and is left out.
Map<String, List<bool>> caseResults(String output) {
  final names = <int, String>{};
  final results = <String, List<bool>>{};
  for (final line in const LineSplitter().convert(output)) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('{')) continue;
    final Object? event;
    try {
      event = jsonDecode(trimmed);
    } on FormatException {
      continue;
    }
    switch (event) {
      case {
        'type': 'testStart',
        'test': {'id': final int id, 'name': final String name},
      }:
        names[id] = name;
      case {
        'type': 'testDone',
        'testID': final int id,
        'result': final String result,
      }:
        final name = names[id];
        if (name == null) continue;
        final separator = name.indexOf(caseSeparator);
        if (separator <= 0) continue;
        final capability = name.substring(0, separator);
        final skipped = event['skipped'] == true;
        results
            .putIfAbsent(capability, () => [])
            .add(result == 'success' && !skipped);
    }
  }
  return results;
}

/// Merges the results of several runs: a capability passes only where every run that holds it
/// passed (SPEC.md section 9).
Map<String, List<bool>> mergeResults(Iterable<Map<String, List<bool>>> runs) {
  final merged = <String, List<bool>>{};
  for (final run in runs) {
    for (final entry in run.entries) {
      merged.putIfAbsent(entry.key, () => []).addAll(entry.value);
    }
  }
  return merged;
}

/// The names of each of [columns], the registry's Dart column of `published` by capability where
/// it is a list, that [api], what the baselines under `tool/api/` declare, declares as spelled,
/// in the registry's order: an empty list where it declares none (SPEC.md section 9).
Map<String, List<String>> publishedNames(
  Map<String, List<String>> columns,
  DeclaredApi api,
) => {
  for (final MapEntry(key: id, value: names) in columns.entries)
    id: [
      for (final name in names)
        if (declaresPublishedName(api, name)) name,
    ],
};

/// The report of SPEC.md section 9: each capability of the registry `pass`, `fail` or `scoped`,
/// and under `published` the names of each capability's Dart column the API baselines declare
/// ([publishedNames]), beside the registry's version and [modelDigest], the digest of the model
/// and the elements' tables on disk as the suite ran (`sdk/SPEC.md` section 11).
///
/// A capability passes only where it ran and every case passed; a scoped one is `scoped`; every
/// other, a capability with no runner included, is `fail`.
Map<String, Object> conformanceReport({
  required Map<String, String> capabilities,
  required int registryVersion,
  required String modelDigest,
  required Map<String, List<bool>> results,
  Map<String, List<String>> published = const {},
  List<Scope> scopes = scopes,
}) {
  final statuses = <String, String>{};
  for (final id in capabilities.keys.toList()..sort()) {
    final layer = capabilities[id] ?? '';
    final cases = results[id] ?? const <bool>[];
    statuses[id] = scopes.any((scope) => scope.covers(id, layer))
        ? 'scoped'
        : cases.isNotEmpty && cases.every((passed) => passed)
        ? 'pass'
        : 'fail';
  }
  return {
    'capabilities': statuses,
    'modelDigest': modelDigest,
    'published': {
      for (final id in published.keys.toList()..sort()) id: [...?published[id]],
    },
    'registryVersion': registryVersion,
    'sdk': 'dart',
  };
}

/// The report as the file holds it: keys sorted, two spaces of indent, a newline at the end, as
/// the other SDKs' reports are written.
String reportText(Map<String, Object> report) =>
    '${const JsonEncoder.withIndent('  ').convert(_sorted(report))}\n';

Object? _sorted(Object? value) => switch (value) {
  final Map<String, Object?> map => {
    for (final key in map.keys.toList()..sort()) key: _sorted(map[key]),
  },
  final List<Object?> list => [for (final item in list) _sorted(item)],
  _ => value,
};

/// What differs between [written], the report on disk, and [run], this run's: the model digest
/// where it moved, each capability whose status moved and each whose published names did, or the
/// whole report where the registry version differs, since a report keyed on another registry
/// counts as no report at all.
///
/// A report written before it carried `published` holds none, and one written before it carried
/// `modelDigest` holds no digest.
List<String> reportDifferences(
  Map<String, Object?>? written,
  Map<String, Object> run,
) {
  if (written == null) return ['no report is written yet'];
  if (written['registryVersion'] != run['registryVersion']) {
    return [
      'the report is keyed on registry version ${written['registryVersion']}, and the registry '
          'is at ${run['registryVersion']}: it counts as no report at all',
    ];
  }
  final before = written['capabilities'];
  final after = run['capabilities'];
  if (before is! Map || after is! Map) {
    return ['the report holds no capabilities'];
  }
  final namesBefore = written['published'] ?? const <String, Object?>{};
  final namesAfter = run['published'] ?? const <String, Object?>{};
  if (namesBefore is! Map || namesAfter is! Map) {
    return ['the report holds no published names'];
  }
  String shown(Object? names) =>
      names is List ? '[${names.join(', ')}]' : 'absent';
  return [
    if (written['modelDigest'] != run['modelDigest'])
      'modelDigest: ${written['modelDigest'] ?? 'absent'} written, ${run['modelDigest']} now',
    for (final id in _keys(before, after))
      if (before[id] != after[id])
        '$id: ${before[id] ?? 'absent'} written, ${after[id] ?? 'absent'} now',
    for (final id in _keys(namesBefore, namesAfter))
      if (!_sameNames(namesBefore[id], namesAfter[id]))
        'published $id: ${shown(namesBefore[id])} written, ${shown(namesAfter[id])} now',
  ];
}

List<String> _keys(Map<Object?, Object?> a, Map<Object?, Object?> b) =>
    {...a.keys, ...b.keys}.map((key) => '$key').toList()..sort();

bool _sameNames(Object? a, Object? b) {
  if (a is! List || b is! List) return a == b;
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index += 1) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
