import 'package:yaml/yaml.dart';

import '../contracts/gate_report.dart';

/// The pure packages: a Dart backend resolves each with no Flutter (SPEC.md section 2).
const List<String> purePackages = [
  'mountaya_client',
  'mountaya_geo',
  'mountaya_admin',
];

/// The admin unit, which nothing here depends on: an app links it only where it names it.
const String adminUnit = 'mountaya_admin';

/// The packages that mean the Flutter SDK is in a resolution.
const Set<String> flutterSdkPackages = {
  'flutter',
  'sky_engine',
  'flutter_test',
};

/// The graph `dart pub deps --json` reports: each package with the packages it depends on.
///
/// A workspace member's edges are its `dependencies` alone, never its `dev_dependencies`, since
/// a consumer resolves no dev dependency of a package it takes.
Map<String, Set<String>> dependencyGraph(Map<String, Object?> deps) {
  final graph = <String, Set<String>>{};
  final packages = deps['packages'];
  if (packages is! List) return graph;
  for (final package in packages) {
    if (package is! Map) continue;
    final name = '${package['name']}';
    final isRoot = package['kind'] == 'root';
    final edges = isRoot
        ? package['directDependencies']
        : package['dependencies'];
    graph.putIfAbsent(name, () => <String>{}).addAll([
      if (edges is List)
        for (final edge in edges) '$edge',
    ]);
  }
  return graph;
}

/// The path from [from] to [to] through [graph], or `null` where none exists.
List<String>? pathBetween(
  Map<String, Set<String>> graph,
  String from,
  String to,
) {
  final previous = <String, String>{};
  final queue = [from];
  final seen = {from};
  while (queue.isNotEmpty) {
    final current = queue.removeAt(0);
    if (current == to) {
      final path = [current];
      var before = previous[current];
      while (before != null) {
        path.insert(0, before);
        before = previous[before];
      }
      return path;
    }
    for (final next in graph[current] ?? const <String>{}) {
      if (seen.add(next)) {
        previous[next] = current;
        queue.add(next);
      }
    }
  }
  return null;
}

/// Walks the workspace's resolution (SPEC.md section 7): no path to Flutter from the pure
/// packages, no path to `maplibre_gl` from anything but the elements package, no edge from the
/// elements package to the navigation plugin, and no path to the admin unit from another package;
/// then reads the pure consumer's own lock, which names no package of the Flutter SDK and holds
/// every pure package.
///
/// [deps] is `dart pub deps --json` at the root; [pureLock] is `consumer/pure/pubspec.lock`, or
/// `null` where the pure consumer has not been resolved.
GateReport checkResolution({
  required Map<String, Object?> deps,
  required String? pureLock,
  String pureLockPath = 'consumer/pure/pubspec.lock',
}) {
  final graph = dependencyGraph(deps);
  final findings = <Finding>[];
  String trail(List<String> path) => path.join(' → ');

  for (final pure in purePackages) {
    if (!graph.containsKey(pure)) {
      findings.add(
        Finding('pubspec.lock', 'the workspace\'s resolution holds no `$pure`'),
      );
      continue;
    }
    for (final sdk in flutterSdkPackages) {
      if (pathBetween(graph, pure, sdk) case final path?) {
        findings.add(
          Finding(
            'pubspec.lock',
            'a Dart backend taking `$pure` would resolve Flutter: ${trail(path)}',
          ),
        );
      }
    }
  }
  for (final member in graph.keys.where(
    (name) => name.startsWith('mountaya_'),
  )) {
    if (member == 'mountaya_elements_flutter' || member == 'mountaya_tool') {
      continue;
    }
    final path = pathBetween(graph, member, 'maplibre_gl');
    if (path != null) {
      findings.add(
        Finding(
          'pubspec.lock',
          '`$member` reaches maplibre_gl, which the elements package alone depends on: ${trail(path)}',
        ),
      );
    }
  }
  for (final member in graph.keys.where(
    (name) => name.startsWith('mountaya_'),
  )) {
    if (member == adminUnit || member == 'mountaya_tool') continue;
    if (pathBetween(graph, member, adminUnit) case final path?) {
      findings.add(
        Finding(
          'pubspec.lock',
          '`$member` reaches the admin unit, which an app links only where it names it: '
              '${trail(path)}',
        ),
      );
    }
  }
  final toNavigation = pathBetween(
    graph,
    'mountaya_elements_flutter',
    'mountaya_navigation_flutter',
  );
  if (graph.containsKey('mountaya_elements_flutter') && toNavigation != null) {
    findings.add(
      Finding(
        'pubspec.lock',
        'the elements package reaches the navigation plugin, so a map-only app would link a '
            'speech engine: ${trail(toNavigation)}',
      ),
    );
  }

  var pureCount = 0;
  if (pureLock == null) {
    findings.add(
      Finding(
        pureLockPath,
        'the pure consumer has not been resolved, so nothing shows the pure packages resolve '
        'without Flutter: run `mise run test:pure` first',
      ),
    );
  } else {
    final lock = loadYaml(pureLock);
    final packages = lock is YamlMap && lock['packages'] is YamlMap
        ? lock['packages'] as YamlMap
        : YamlMap();
    pureCount = packages.length;
    for (final name in packages.keys) {
      if (flutterSdkPackages.contains('$name') || '$name' == 'maplibre_gl') {
        findings.add(
          Finding(
            pureLockPath,
            'the pure consumer\'s own resolution holds `$name`',
          ),
        );
      }
    }
    final sdks = lock is YamlMap ? lock['sdks'] : null;
    if (sdks is YamlMap && sdks.containsKey('flutter')) {
      findings.add(
        Finding(
          pureLockPath,
          'the pure consumer\'s own resolution asks for a Flutter SDK',
        ),
      );
    }
    for (final pure in purePackages) {
      if (!packages.containsKey(pure)) {
        findings.add(
          Finding(
            pureLockPath,
            'the pure consumer\'s own resolution holds no `$pure`',
          ),
        );
      }
    }
  }

  return GateReport(
    gate: 'lint:resolution',
    checked:
        '${graph.length} packages in the workspace\'s resolution walked from each member, and '
        '${pureLock == null ? 'no' : '$pureCount packages in the'} pure consumer\'s own',
    findings: findings,
  );
}
