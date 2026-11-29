import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../../coverage/rules/coverage.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';
import 'dates.dart';
import 'published_names.dart';
import 'runner_exemptions.dart';

/// What the boundary scans read beyond the files: the contract, and what the analyzer resolved.
final class BoundaryContext {
  /// A context; every part is optional, and a scan whose input is absent says so in a note.
  const BoundaryContext({
    this.published = const {},
    this.capabilities,
    this.fixtureConstants = const {},
    this.rendererTypedRules,
    this.publicCapabilities = const {},
    this.runnerExemptions = runnerImportExemptions,
  });

  /// What each package publishes, by package name.
  final Map<String, PublishedNames> published;

  /// Every capability of `sdk/registry.yaml`, by id, with its layer; `null` where the contract
  /// checkout is absent.
  final Map<String, String>? capabilities;

  /// The fixtures' constants distinctive enough to name a rule where one is written: numbers
  /// with four significant digits or more, as their JSON spells them.
  final Set<String> fixtureConstants;

  /// The files under a Flutter package's `rules/`, each with whether it names a Flutter,
  /// `dart:ui` or `maplibre_gl` type; `null` where the analyzer could not resolve them.
  final Map<String, bool>? rendererTypedRules;

  /// The capabilities the registry marks `api: true`, whose runners import the public libraries
  /// alone.
  final Set<String> publicCapabilities;

  /// The runners of an `api: true` capability allowed an import of `lib/src/`, each with its
  /// sentence.
  final Map<String, String> runnerExemptions;
}

/// What a package's libraries never import, each with the reason SPEC.md section 7 gives.
typedef _Refusal = ({
  bool Function(String uri) matches,
  String because,
  String? unlessUnder,
});

bool _isFlutterLibrary(String uri) =>
    uri.startsWith('package:flutter/') || uri == 'dart:ui';
bool _under(String uri, String package) => uri.startsWith('package:$package/');

const _designSystems = {'material_ui', 'cupertino_ui'};
const _mapEngines = {
  'apple_maps_flutter',
  'flutter_map',
  'google_maps_flutter',
  'mapbox_gl',
  'mapbox_maps_flutter',
};

/// The packages no Flutter package here depends on: a state-management, location, speech or
/// map plugin, and anything that reaches native code through FFI or JNI (SPEC.md section 7).
const Map<String, String> refusedDependencies = {
  'background_location':
      'a location plugin: the package\'s own native side reads location',
  'bloc':
      'a state-management package is an architecture imposed on every consumer',
  'ffi': 'no `dart:ffi` anywhere',
  'flutter_background_geolocation':
      'a location plugin: the package\'s own native side reads location',
  'flutter_bloc':
      'a state-management package is an architecture imposed on every consumer',
  'flutter_hooks':
      'a state-management package is an architecture imposed on every consumer',
  'flutter_mobx':
      'a state-management package is an architecture imposed on every consumer',
  'flutter_redux':
      'a state-management package is an architecture imposed on every consumer',
  'flutter_riverpod':
      'a state-management package is an architecture imposed on every consumer',
  'flutter_tts':
      'a speech plugin: the navigation package\'s own native side speaks',
  'geolocator':
      'a location plugin: the package\'s own native side reads location',
  'get':
      'a state-management package is an architecture imposed on every consumer',
  'get_it':
      'a state-management package is an architecture imposed on every consumer',
  'hooks_riverpod':
      'a state-management package is an architecture imposed on every consumer',
  'jni': 'no native code reached through JNI: Pigeon prints the platform-channel form alone',
  'location':
      'a location plugin: the package\'s own native side reads location',
  'mobx':
      'a state-management package is an architecture imposed on every consumer',
  'provider':
      'a state-management package is an architecture imposed on every consumer',
  'redux':
      'a state-management package is an architecture imposed on every consumer',
  'riverpod':
      'a state-management package is an architecture imposed on every consumer',
  'speech_to_text':
      'a speech plugin: the navigation package\'s own native side speaks',
  'text_to_speech':
      'a speech plugin: the navigation package\'s own native side speaks',
  'apple_maps_flutter': 'MapLibre is the one map engine',
  'flutter_map': 'MapLibre is the one map engine',
  'google_maps_flutter': 'MapLibre is the one map engine',
  'mapbox_gl': 'MapLibre is the one map engine',
  'mapbox_maps_flutter': 'MapLibre is the one map engine',
};

/// MapLibre's calls that add a layer to a style, each a place a layer could skip the one
/// registry that reads `geo.layers.order`.
const Set<String> addLayerCalls = {
  'addCircleLayer',
  'addFillExtrusionLayer',
  'addFillLayer',
  'addHeatmapLayer',
  'addHillshadeLayer',
  'addLayer',
  'addLayerAt',
  'addLayerBelow',
  'addLineLayer',
  'addRasterLayer',
  'addSymbolLayer',
};

/// The names that read the environment, refused outside `seams/` (SPEC.md section 7).
const Map<String, String> environmentNames = {
  'BasicMessageChannel': 'a platform channel',
  'EventChannel': 'a platform channel',
  'MethodChannel': 'a platform channel',
  'OptionalMethodChannel': 'a platform channel',
  'Platform': 'the host the code runs on',
  'PlatformDispatcher': 'the platform\'s locales and settings',
  'Random': 'a random source',
  'Stopwatch': 'the wall clock',
  'platformDispatcher': 'the platform\'s locales and settings',
};

/// The qualified reads that read the environment, refused outside `seams/`.
const Map<String, String> environmentReads = {
  'DateTime.now':
      'the wall clock: time comes from `package:clock` or a timer seam',
  'DateTime.timestamp':
      'the wall clock: time comes from `package:clock` or a timer seam',
  'Intl.defaultLocale':
      'the ambient locale: a formatter takes its locale explicitly',
  'Intl.systemLocale':
      'the ambient locale: a formatter takes its locale explicitly',
};

/// The words of a navigation library or a sibling SDK, which no plugin here names.
final RegExp siblingVocabulary = RegExp(
  r'ferrostar|uniffi|MapboxNavigation|com\.mapbox\.navigation|org\.maplibre\.navigation|'
  r'import\s+Mountaya(Client|Geo|Navigation|Elements)\b|import\s+com\.mountaya\.(client|geo)\.',
  caseSensitive: false,
);

List<_Refusal> _importRefusals(String package) {
  final others = {
    'mountaya_client',
    'mountaya_admin',
    'mountaya_geo',
    'mountaya_navigation_flutter',
    'mountaya_elements_flutter',
  }..remove(package);
  final adminUnit = (
    matches: (String uri) => _under(uri, 'mountaya_admin'),
    because:
        'the admin unit is a server\'s, and an app that draws a map or navigates links the core '
        'alone',
    unlessUnder: null,
  );
  final designSystem = <_Refusal>[
    (
      matches: (uri) =>
          uri == 'package:flutter/material.dart' ||
          uri == 'package:flutter/cupertino.dart' ||
          _designSystems.any((name) => _under(uri, name)),
      because:
          'Material and Cupertino are design systems, and this SDK brings none',
      unlessUnder: null,
    ),
  ];
  final http = (
    matches: (String uri) => _under(uri, 'http'),
    because: 'the client is the one type that reaches the network',
    unlessUnder: null,
  );
  switch (package) {
    case 'mountaya_client':
      return [
        (
          matches: _isFlutterLibrary,
          because: 'the transport is pure Dart and runs on the VM',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'maplibre_gl'),
          because: 'MapLibre belongs to mountaya_elements_flutter alone',
          unlessUnder: null,
        ),
        (
          matches: (uri) => others.any((name) => _under(uri, name)),
          because:
              'the client depends on no other Mountaya package, the admin unit, which depends on '
              'it, included',
          unlessUnder: null,
        ),
      ];
    case 'mountaya_admin':
      return [
        (
          matches: _isFlutterLibrary,
          because: 'the admin unit is pure Dart and runs on the VM',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'maplibre_gl'),
          because: 'MapLibre belongs to mountaya_elements_flutter alone',
          unlessUnder: null,
        ),
        (
          matches: (uri) => others
              .difference({'mountaya_client'})
              .any((name) => _under(uri, name)),
          because: 'the admin unit depends on the core alone',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'http') || uri == 'dart:io',
          because:
              'the admin unit calls through the client it extends, the one type that reaches the '
              'network',
          unlessUnder: null,
        ),
      ];
    case 'mountaya_geo':
      return [
        (
          matches: _isFlutterLibrary,
          because: 'the geo layer imports no UI framework',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'maplibre_gl'),
          because: 'MapLibre belongs to mountaya_elements_flutter alone',
          unlessUnder: null,
        ),
        (
          matches: (uri) => others
              .difference({'mountaya_client'})
              .any((name) => _under(uri, name)),
          because: 'Geo depends on the client alone',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'http'),
          because: 'the geo layer never reaches the network',
          unlessUnder: null,
        ),
        (
          matches: (uri) => uri == 'dart:io',
          because: 'the geo layer never reaches the network, and reads the environment in seams/ alone',
          unlessUnder: 'seams',
        ),
      ];
    case 'mountaya_navigation_flutter':
      return [
        (
          matches: (uri) =>
              _isFlutterLibrary(uri) &&
              uri != 'package:flutter/services.dart' &&
              uri != 'package:flutter/foundation.dart',
          because: 'navigation needs Flutter for its channel alone: services.dart and foundation.dart',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'maplibre_gl'),
          because: 'a navigation app with no map ships no MapLibre',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'mountaya_elements_flutter'),
          because: 'the elements render the navigation state Geo declares, and neither names the other',
          unlessUnder: null,
        ),
        adminUnit,
        http,
        ...designSystem,
      ];
    case 'mountaya_elements_flutter':
      return [
        http,
        ...designSystem,
        (
          matches: (uri) => _under(uri, 'maplibre_gl'),
          because: 'the renderer topic is the one that knows maplibre_gl',
          unlessUnder: 'renderer',
        ),
        (
          matches: (uri) => _mapEngines.any((name) => _under(uri, name)),
          because: 'MapLibre is the one map engine',
          unlessUnder: null,
        ),
        (
          matches: (uri) => _under(uri, 'mountaya_navigation_flutter'),
          because: 'a map-only app links no speech engine: the elements render the state Geo declares',
          unlessUnder: null,
        ),
        adminUnit,
      ];
    default:
      return const [];
  }
}

/// The topic directory a library file sits under, `lib/src/<topic>/`, or `null` for a public
/// library.
String? topicOf(String file) {
  final segments = p.split(file);
  final src = segments.lastIndexOf('src');
  if (src < 1 || segments[src - 1] != 'lib' || src + 1 >= segments.length - 1) {
    return null;
  }
  return segments[src + 1];
}

bool _inSeams(String file) => p.split(file).contains('seams');

/// Applies the boundary table of SPEC.md section 7 to every published package of [workspace]:
/// the imports and names each package's libraries refuse, the dependencies its pubspec refuses,
/// the environment read outside `seams/`, `dart:ffi` anywhere, the negative gate, the native
/// sides, a Flutter package's rule that names no Flutter or `maplibre_gl` type, and a date
/// written for a reader outside its one home, in a package, an example or a consumer.
GateReport checkBoundaries(Workspace workspace, BoundaryContext context) {
  final findings = <Finding>[];
  final notes = <String>[];
  var files = 0;

  final client = context.published['mountaya_client'];
  final transportNames = client == null
      ? <String>{}
      : {
          for (final topic in ['transport', 'session'])
            ...client.declaredUnder(
              p.join(
                workspace.member('mountaya_client')?.directory ?? '',
                'lib',
                'src',
                topic,
              ),
            ),
        };

  for (final member in workspace.packages) {
    final refusals = _importRefusals(member.name);
    for (final file in libraryFiles(workspace, member)) {
      files += 1;
      final source = DartSource.read(file);
      final path = workspace.relative(file);
      final topic = topicOf(file);
      for (final import in [
        ...source.imports,
        ...source.exports.map((e) => (uri: e.uri, prefix: null, line: e.line)),
      ]) {
        for (final refusal in refusals) {
          if (!refusal.matches(import.uri)) continue;
          if (refusal.unlessUnder != null && topic == refusal.unlessUnder) {
            continue;
          }
          if (refusal.unlessUnder == 'seams' && _inSeams(file)) continue;
          findings.add(
            Finding(
              path,
              'imports `${import.uri}`, and ${refusal.because}',
              line: import.line,
            ),
          );
        }
      }
      final visitor = _NameScan(
        source,
        path,
        member.name,
        topic,
        transportNames,
      );
      source.unit.accept(visitor);
      findings.addAll(visitor.findings);

      if (member.name == 'mountaya_navigation_flutter' &&
          p.split(file).contains('rules')) {
        findings.add(
          Finding(
            path,
            'a rule in the navigation package: a rule a Swift or Kotlin port would need belongs '
            'in mountaya_geo, the guidance plan and the prompt due among them',
          ),
        );
      }
    }
    findings.addAll(_pubspecFindings(workspace, member));
  }

  findings.addAll(_ffiFindings(workspace));
  findings.addAll(dateFindings(workspace));
  for (final MapEntry(key: path, value: sentence) in dateHomes.entries) {
    notes.add('the home of every date, $path: $sentence');
  }
  findings.addAll(_runnerImports(workspace, context, notes));
  findings.addAll(_rulesWithoutRendererTypes(workspace, context, notes));

  final capabilities = context.capabilities;
  if (capabilities == null) {
    notes.add(
      'the schemas checkout is absent, so the negative gate and the native scan read no '
      'capability id: set MOUNTAYA_SCHEMAS_DIR or check it out beside',
    );
  }
  findings.addAll(_negativeGate(workspace, capabilities ?? const {}));
  findings.addAll(
    _nativeFindings(workspace, context, capabilities ?? const {}),
  );

  return GateReport(
    gate: 'lint:boundaries',
    checked:
        '$files library files of ${workspace.packages.length} packages, their pubspecs, the '
        'plugins\' native sides, and the dates the examples and the consumers write',
    findings: findings,
    notes: notes,
  );
}

final class _NameScan extends RecursiveAstVisitor<void> {
  _NameScan(
    this.source,
    this.path,
    this.package,
    this.topic,
    this.transportNames,
  ) : inSeams = _inSeams(source.path);

  final DartSource source;
  final String path;
  final String package;
  final String? topic;
  final Set<String> transportNames;
  final bool inSeams;
  final List<Finding> findings = [];

  void find(AstNode node, String message) =>
      findings.add(Finding(path, message, line: source.lineOf(node.offset)));

  void _name(AstNode node, String name) {
    if (!inSeams) {
      if (environmentNames[name] case final what?) {
        find(
          node,
          'names `$name`, $what, which is read in a `seams/` topic alone',
        );
      }
    }
    switch (package) {
      case 'mountaya_client':
        if (name == 'HttpClient' && topic != 'transport' && !inSeams) {
          find(
            node,
            'names `HttpClient` outside the transport, the one type that reaches the network',
          );
        }
      case 'mountaya_geo':
        if (name == 'Mountaya' || name == 'SessionTokenEngine') {
          find(
            node,
            'names `$name`, and the geo layer never names the client or its session engine',
          );
        } else if (transportNames.contains(name)) {
          find(
            node,
            'names `$name`, the transport\'s, and the geo layer never names the transport',
          );
        }
    }
  }

  @override
  void visitNamedType(NamedType node) {
    _name(node, node.name.lexeme);
    super.visitNamedType(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    _name(node, node.name);
    super.visitSimpleIdentifier(node);
  }

  void _qualified(AstNode node, String target, String name) {
    if (inSeams) return;
    if (environmentReads['$target.$name'] case final what?) {
      find(node, 'reads `$target.$name`, $what');
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _qualified(node, node.prefix.name, node.identifier.name);
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final name = node.methodName.name;
    if (target is SimpleIdentifier) _qualified(node, target.name, name);
    if (_constructsNoClient && target == null && name == 'Mountaya') {
      find(
        node,
        'constructs a `Mountaya`, and nothing below the app constructs a client',
      );
    }
    if (package == 'mountaya_elements_flutter' &&
        addLayerCalls.contains(name)) {
      final inRegistry =
          topic == 'renderer' && p.split(source.path).contains('engines');
      if (!inRegistry) {
        find(
          node,
          'calls `$name`, and a layer is added through the one registry that reads '
          '`geo.layers.order`, in renderer/engines/ alone',
        );
      }
    }
    super.visitMethodInvocation(node);
  }

  /// Whether the package is handed the app's client and never makes one: a Flutter package, and
  /// the admin unit, which extends the client it is read on.
  bool get _constructsNoClient =>
      package.endsWith('_flutter') || package == 'mountaya_admin';

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (_constructsNoClient &&
        node.constructorName.type.name.lexeme == 'Mountaya') {
      find(
        node,
        'constructs a `Mountaya`, and nothing below the app constructs a client',
      );
    }
    super.visitInstanceCreationExpression(node);
  }
}

List<Finding> _pubspecFindings(Workspace workspace, WorkspaceMember member) {
  final findings = <Finding>[];
  final path = workspace.relative(member.resolve('pubspec.yaml'));
  if (member.usesFlutter) {
    for (final dependency in member.dependencies) {
      if (refusedDependencies[dependency] case final because?) {
        findings.add(Finding(path, 'depends on `$dependency`: $because'));
      }
    }
  }
  final refusedEdges = switch (member.name) {
    'mountaya_elements_flutter' => {
      'mountaya_navigation_flutter',
      'mountaya_admin',
    },
    'mountaya_navigation_flutter' => {
      'maplibre_gl',
      'mountaya_elements_flutter',
      'mountaya_admin',
    },
    'mountaya_client' => {
      'flutter',
      'maplibre_gl',
      'mountaya_admin',
      'mountaya_geo',
      'mountaya_navigation_flutter',
      'mountaya_elements_flutter',
    },
    'mountaya_admin' => {
      'flutter',
      'maplibre_gl',
      'http',
      'mountaya_geo',
      'mountaya_navigation_flutter',
      'mountaya_elements_flutter',
    },
    'mountaya_geo' => {
      'flutter',
      'maplibre_gl',
      'http',
      'mountaya_admin',
      'mountaya_navigation_flutter',
      'mountaya_elements_flutter',
    },
    _ => const <String>{},
  };
  for (final dependency in member.dependencies.intersection(refusedEdges)) {
    findings.add(
      Finding(
        path,
        'depends on `$dependency`, an edge SPEC.md section 2\'s graph does not draw',
      ),
    );
  }
  final pubspec = loadYaml(
    File(member.resolve('pubspec.yaml')).readAsStringSync(),
  );
  if (pubspec is YamlMap && '${pubspec['flutter']}'.contains('ffiPlugin')) {
    findings.add(
      Finding(
        path,
        'declares an FFI plugin, and no package reaches native code through `dart:ffi`',
      ),
    );
  }
  return findings;
}

/// No `dart:ffi` in any package, test, tool, consumer or example, printed files included (SPEC.md
/// section 7), and no Pigeon declaration asking for its FFI or JNI form.
List<Finding> _ffiFindings(Workspace workspace) {
  final findings = <Finding>[];
  final roots = [
    for (final member in workspace.members) member.directory,
    for (final outside in outsideDirectories) p.join(workspace.root, outside),
  ];
  for (final root in roots) {
    for (final file in filesUnder(root)) {
      final source = DartSource.read(file);
      for (final import in [
        ...source.imports,
        ...source.exports.map((e) => (uri: e.uri, prefix: null, line: e.line)),
      ]) {
        if (import.uri == 'dart:ffi' ||
            _under(import.uri, 'ffi') ||
            _under(import.uri, 'jni')) {
          findings.add(
            Finding(
              workspace.relative(file),
              'imports `${import.uri}`: no `dart:ffi` anywhere, and every rule a fixture proves is '
              'compiled from this repository\'s Dart',
              line: import.line,
            ),
          );
        }
      }
    }
  }
  for (final member in workspace.packages) {
    for (final directory in ['pigeon', 'pigeons']) {
      for (final file in filesUnder(member.resolve(directory))) {
        final text = File(file).readAsStringSync();
        final match = RegExp(
          r'\b(useJni|useFfi|jniOptions|ffiOptions)\b',
          caseSensitive: false,
        ).firstMatch(text);
        if (match != null) {
          findings.add(
            Finding(
              workspace.relative(file),
              'asks Pigeon for `${match[0]}`: Pigeon prints its platform-channel form alone',
            ),
          );
        }
      }
    }
  }
  return findings;
}

/// A file under a Flutter package's `rules/` names a Flutter or `maplibre_gl` type, or is named
/// by a `map.*` runner, or it belongs in Geo.
List<Finding> _rulesWithoutRendererTypes(
  Workspace workspace,
  BoundaryContext context,
  List<String> notes,
) {
  final findings = <Finding>[];
  final typed = context.rendererTypedRules;
  if (typed == null) {
    notes.add(
      'the analyzer did not resolve the Flutter packages, so a rule\'s Flutter types are read '
      'from its imports: run `flutter pub get` at the root',
    );
  }
  for (final member in workspace.packages) {
    if (!member.usesFlutter) continue;
    final runnerText =
        [
              for (final file in filesUnder(
                member.resolve(p.join('test', 'conformance')),
              ))
                File(file).readAsStringSync(),
            ]
            .where(
              (text) =>
                  text.contains("conformance('map.") ||
                  text.contains('conformance("map.'),
            )
            .join('\n');
    for (final file in libraryFiles(workspace, member)) {
      if (!p.split(file).contains('rules')) continue;
      final source = DartSource.read(file);
      final names = [
        for (final declared in topLevelNames(source.unit)) declared.name,
      ];
      final namedByMapRunner = names.any(
        (name) =>
            !isPrivate(name) &&
            RegExp('\\b${RegExp.escape(name)}\\b').hasMatch(runnerText),
      );
      if (namedByMapRunner) continue;
      final rendererTyped =
          typed?[file] ??
          source.imports.any(
            (import) =>
                _isFlutterLibrary(import.uri) ||
                _under(import.uri, 'maplibre_gl'),
          );
      if (!rendererTyped) {
        findings.add(
          Finding(
            workspace.relative(file),
            'a rule that names no Flutter or maplibre_gl type and that no map.* runner names: a '
            'rule a Swift or Kotlin port would need belongs in mountaya_geo',
          ),
        );
      }
    }
  }
  return findings;
}

/// A capability id outside the `map` layer that appears in a Flutter package fails (SPEC.md
/// section 9): a transport or geo rule reimplemented there is the drift the layers forbid.
List<Finding> _negativeGate(
  Workspace workspace,
  Map<String, String> capabilities,
) {
  final findings = <Finding>[];
  final ids = [
    for (final entry in capabilities.entries)
      if (entry.value != 'map') entry.key,
  ];
  if (ids.isEmpty) return findings;
  final pattern = RegExp(
    '(?<![\\w.-])(${ids.map(RegExp.escape).join('|')})(?![\\w-]|\\.[\\w])',
  );
  for (final member in workspace.packages) {
    if (!member.usesFlutter) continue;
    for (final file in filesUnder(
      member.directory,
      extensions: const {
        '.dart',
        '.kt',
        '.kts',
        '.swift',
        '.yaml',
        '.md',
        '.json',
        '.m',
        '.h',
      },
    )) {
      final lines = File(file).readAsLinesSync();
      for (var index = 0; index < lines.length; index += 1) {
        for (final match in pattern.allMatches(lines[index])) {
          findings.add(
            Finding(
              workspace.relative(file),
              'names `${match[1]}`, a ${capabilities[match[1]]} capability: no capability outside '
              'the map layer belongs in a Flutter package',
              line: index + 1,
            ),
          );
        }
      }
    }
  }
  return findings;
}

/// The plugins' native sides read the platform and decide nothing: a capability id, a fixture's
/// constant, a rule Geo publishes, a navigation library or a sibling SDK's type there is a rule
/// this SDK has written twice (SPEC.md section 7).
List<Finding> _nativeFindings(
  Workspace workspace,
  BoundaryContext context,
  Map<String, String> capabilities,
) {
  final findings = <Finding>[];
  final geo = context.published['mountaya_geo'];
  final geoFile = geo == null ? const <String>{} : geo.names;
  final rules = {
    for (final name in geoFile)
      if (name.length >= 6 && name[0].toLowerCase() == name[0]) name,
  };
  final ids = capabilities.keys.toList();
  for (final member in workspace.packages) {
    if (!member.usesFlutter) continue;
    for (final platform in ['android', 'ios']) {
      for (final file in filesUnder(
        member.resolve(platform),
        extensions: const {'.kt', '.java', '.swift', '.m', '.h', '.mm'},
      )) {
        final path = workspace.relative(file);
        if (isPrinted(path, root: workspace.root)) continue;
        final lines = File(file).readAsLinesSync();
        for (var index = 0; index < lines.length; index += 1) {
          final line = lines[index];
          void find(String message) =>
              findings.add(Finding(path, message, line: index + 1));
          for (final id in ids) {
            if (line.contains(id)) {
              find('names the capability `$id`: a native side decides nothing');
            }
          }
          for (final constant in context.fixtureConstants) {
            if (RegExp('(?<![\\d.])${RegExp.escape(constant)}(?![\\d])')
                .hasMatch(line)) {
              find(
                'writes `$constant`, a constant the fixtures state: a native side decides nothing',
              );
            }
          }
          for (final token in RegExp(
            r'[A-Za-z_][A-Za-z0-9_]*',
          ).allMatches(line)) {
            if (rules.contains(token[0])) {
              find(
                'names `${token[0]}`, a rule mountaya_geo publishes: a native side decides nothing',
              );
            }
          }
          if (siblingVocabulary.firstMatch(line) case final match?) {
            find(
              'names `${match[0]}`: no navigation library and no sibling SDK is linked here',
            );
          }
        }
      }
    }
  }
  return findings;
}

/// The constants of a fixture's `constants` member distinctive enough that one written in a
/// native side is a rule written there: numbers with four significant digits or more.
Set<String> distinctiveConstants(Object? constants) {
  final found = <String>{};
  void walk(Object? value) {
    switch (value) {
      case final Map<Object?, Object?> map:
        map.values.forEach(walk);
      case final List<Object?> list:
        list.forEach(walk);
      case final double number
          when number.isFinite && number != number.roundToDouble():
        final digits = number
            .toString()
            .replaceAll(RegExp(r'[^0-9]'), '')
            .replaceFirst(RegExp('^0+'), '');
        if (digits.length >= 4) found.add(number.toString());
      default:
        break;
    }
  }

  walk(constants);
  return found;
}

/// An `api: true` capability's runner reaches it through its package's public libraries alone,
/// which proves a consumer can (SPEC.md section 9); an import of the package's `lib/src/` there is
/// refused unless the runner is exempt with its sentence.
List<Finding> _runnerImports(
  Workspace workspace,
  BoundaryContext context,
  List<String> notes,
) {
  final findings = <Finding>[];
  final used = <String>{};
  for (final member in workspace.packages) {
    final conformance = member.resolve(p.join('test', 'conformance'));
    for (final file in filesUnder(conformance)) {
      final path = workspace.relative(file);
      final source = DartSource.read(file);
      final public = [
        for (final runner in runnersIn(source.text, path))
          if (context.publicCapabilities.contains(runner.id)) runner.id,
      ];
      if (public.isEmpty) continue;
      final private = [
        for (final import in source.imports)
          if (import.uri.startsWith('package:${member.name}/src/')) import,
      ];
      if (private.isEmpty) continue;
      if (context.runnerExemptions.containsKey(path)) {
        used.add(path);
        continue;
      }
      for (final import in private) {
        findings.add(
          Finding(
            path,
            'runs `${public.first}`, an api: true capability, and imports `${import.uri}`: its '
            'runner reaches it through the public libraries alone',
            line: import.line,
          ),
        );
      }
    }
  }
  for (final entry in context.runnerExemptions.entries) {
    if (used.contains(entry.key)) {
      notes.add('${entry.key} imports lib/src/: ${entry.value}');
    } else if (context.publicCapabilities.isNotEmpty) {
      findings.add(
        Finding(
          'tool/lib/src/gates/rules/runner_exemptions.dart',
          'the exemption for ${entry.key} matches no runner importing lib/src/: remove it',
        ),
      );
    }
  }
  return findings;
}
