import '../contracts/app_size.dart';

/// What Flutter appends to the name of the node holding the Dart AOT snapshot: `libapp.so (Dart
/// AOT)` in an APK, `App (Dart AOT)` in an iOS app.
const String dartAotSuffix = ' (Dart AOT)';

/// The Dart AOT snapshot of one build as Flutter's size analysis accounts for it: every byte it
/// attributes, and each package's bytes, by the package's name.
typedef SnapshotBytes = ({int total, Map<String, int> packages});

/// Reads the size analysis `flutter build <platform> --release --analyze-size` writes into the
/// Dart AOT snapshot's bytes, package by package.
///
/// The analysis is the build's tree of files, each node `{"n": name, "value": bytes, "children":
/// [...]}`, and the snapshot's node, named with [dartAotSuffix], holds the treemap
/// `package:vm_snapshot_analysis` prints of it. Each node directly under the snapshot is named from
/// the owner of what it holds: `package:<name>` before its first `/` for a package's libraries,
/// `dart:<name>` for the SDK's, and `@stubs`, `@shared` or `@unknown` for what no library owns. A
/// leaf alone carries a `value`, so a node's bytes are its leaves', and a package's are the leaves'
/// of every node its name opens.
///
/// Throws a [FormatException] where the analysis holds no Dart AOT snapshot.
SnapshotBytes readSnapshotBytes(Object? analysis) {
  final snapshot = _snapshotNode(analysis);
  if (snapshot == null) {
    throw const FormatException(
      'the analysis holds no node named "... (Dart AOT)": it is no analysis of a release build',
    );
  }
  final packages = <String, int>{};
  var total = 0;
  final children = snapshot['children'];
  if (children is List<Object?>) {
    for (final child in children) {
      final bytes = _leafBytes(child);
      total += bytes;
      if (child case {'n': final String name}) {
        final owner = name.split('/').first;
        if (owner.startsWith('package:')) {
          final package = owner.substring('package:'.length);
          packages[package] = (packages[package] ?? 0) + bytes;
        }
      }
    }
  }
  return (total: total, packages: packages);
}

/// The figures the gate holds a build of the scenario [scenario] to, measured with Flutter
/// [flutter]: the bytes of each of [sdkPackages], the packages the workspace publishes, and of each
/// package of [brought], the packages the SDK brings with the version the app resolved
/// ([broughtBySdk]).
///
/// A package the snapshot does not hold weighs 0.
AppSize measureAppSize(
  SnapshotBytes snapshot, {
  required Iterable<String> sdkPackages,
  required Map<String, String> brought,
  required String flutter,
  required int scenario,
}) => AppSize(
  flutter: flutter,
  scenario: scenario,
  snapshot: snapshot.total,
  packages: {
    for (final package in sdkPackages) package: snapshot.packages[package] ?? 0,
  },
  brought: {
    for (final MapEntry(key: package, value: version) in brought.entries)
      package: (version: version, bytes: snapshot.packages[package] ?? 0),
  },
);

/// The third-party packages the SDK brings into the app whose resolution `dart pub deps --json`
/// reports as [deps], each with the version resolved: every package a package of [sdkPackages]
/// reaches through its dependencies that the app does not reach through a dependency of its own,
/// the SDK's packages, the app itself and the packages the Flutter SDK carries left out (SPEC.md
/// section 7).
///
/// The app's own dependencies are its root's `dependencies`, never its dev dependencies, which no
/// release build holds; what one of them reaches, Flutter's own packages among them, the app would
/// hold without the SDK, so it is no share of the SDK's.
Map<String, String> broughtBySdk(
  Map<String, Object?> deps, {
  required Set<String> sdkPackages,
}) {
  final graph = <String, Set<String>>{};
  final versions = <String, String>{};
  final carried = <String>{};
  String? root;
  final own = <String>{};
  if (deps['packages'] case final List<Object?> packages) {
    for (final package in packages) {
      if (package is! Map<String, Object?>) continue;
      final name = '${package['name']}';
      versions[name] = '${package['version']}';
      if (package['source'] == 'sdk') carried.add(name);
      final edges = <String>{
        if (package['dependencies'] case final List<Object?> dependencies)
          for (final edge in dependencies) '$edge',
      };
      graph[name] = edges;
      if (package['kind'] == 'root') {
        root = name;
        if (package['directDependencies'] case final List<Object?> direct) {
          own.addAll([for (final edge in direct) '$edge']);
        }
      }
    }
  }
  Set<String> reached(Iterable<String> from) {
    final seen = <String>{};
    final queue = [...from];
    while (queue.isNotEmpty) {
      final next = queue.removeLast();
      if (!seen.add(next)) continue;
      queue.addAll(graph[next] ?? const <String>{});
    }
    return seen;
  }

  final bySdk = reached(sdkPackages.where(graph.containsKey));
  final byApp = reached(own.difference(sdkPackages));
  final brought =
      bySdk.difference(byApp).difference(sdkPackages).difference(carried)
        ..remove(root);
  return {
    for (final package in brought.toList()..sort())
      package: versions[package] ?? '',
  };
}

/// The platform whose build [analysis] describes, read from the `type` Flutter writes at its root,
/// or `null` where it names none the gate builds.
SizePlatform? platformOfAnalysis(Object? analysis) {
  if (analysis case {'type': final String type}) {
    for (final platform in SizePlatform.values) {
      if (platform.analysisType == type) return platform;
    }
  }
  return null;
}

/// The path of the size analysis a build wrote, read from the line Flutter prints once it has
/// written one, or `null` where [line] is not that line.
String? analysisPathIn(String line) {
  final plain = line.replaceAll(RegExp(r'\x1B\[[0-9;]*m'), '').trimRight();
  final match = RegExp(
    r'A summary of your (?:APK|AAB|iOS bundle) analysis can be found at: (.+)$',
  ).firstMatch(plain);
  return match?[1]?.trim();
}

Map<Object?, Object?>? _snapshotNode(Object? node) {
  if (node is! Map<Object?, Object?>) return null;
  final name = node['n'];
  if (name is String && name.endsWith(dartAotSuffix)) return node;
  final children = node['children'];
  if (children is! List<Object?>) return null;
  for (final child in children) {
    if (_snapshotNode(child) case final found?) return found;
  }
  return null;
}

int _leafBytes(Object? node) {
  if (node is! Map<Object?, Object?>) return 0;
  final children = node['children'];
  if (children is List<Object?> && children.isNotEmpty) {
    var bytes = 0;
    for (final child in children) {
      bytes += _leafBytes(child);
    }
    return bytes;
  }
  final value = node['value'];
  return value is num ? value.toInt() : 0;
}
