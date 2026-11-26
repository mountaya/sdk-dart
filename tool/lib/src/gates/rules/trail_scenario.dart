import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'licence.dart';

/// The name this SDK is listed under in the scenario's `sdks`.
const String trailSdk = 'dart';

/// The examples under the root: Trail, the app, and its session server, each a package of its
/// own outside the workspace.
const String examplesDirectory = 'examples';

/// Trail, the Flutter app (`mountaya_trail`).
const String trailApp = 'examples/trail';

/// Trail's session server, a pure Dart package on the VM (`mountaya_trail_session`).
const String trailSessionServer = 'examples/trail_session';

/// The app's copy of the contract's demo itinerary, `sdk/trail/itinerary.json`.
const String trailItineraryCopy = 'examples/trail/assets/itinerary.json';

/// The files a step is marked in: the Dart of both packages, and the Swift and Kotlin of the
/// app's own platform channel.
const Set<String> markedExtensions = {'.dart', '.swift', '.kt'};

/// A marker, the comment that names the step the code under it does: `// trail: <id>`.
final RegExp trailMarker = RegExp(r'//+\s*trail:\s*(\S+)');

/// A value shaped as a key or a session token, as the contract's `sdk/SPEC.md` §1 documents the
/// shape: the credential's prefix, `pk_` for a publishable key, `sk_` for a secret key or `sess_`
/// for a session token, then 32 lowercase hex characters.
final RegExp credentialShape = RegExp('(pk|sk|sess)_[0-9a-f]{32}');

/// What each prefix of [credentialShape] is, as a finding names it, never quoting the value.
const Map<String, String> credentialKinds = {
  'pk': 'a publishable key',
  'sk': 'a secret key',
  'sess': 'a session token',
};

/// The shape [credentialShape] matches, as a finding words it.
const String keyShapeWords = 'a prefix and 32 lowercase hex characters';

/// The prefix a session token opens with, in either of its shapes.
const String sessionTokenPrefix = 'sess_';

/// The session token's other shape, as a finding words it: the one the contract's `sdk/SPEC.md`
/// gives a token where a studio host reads it ([isSessionTokenAt]).
const String sessionTokenShapeWords =
    '`sess_`, a payload of unpadded base64url JSON, a `.` and a signature';

/// Whether a session token in the shape the contract's `sdk/SPEC.md` gives it where a studio host
/// reads one stands in [line] from [start], just after its [sessionTokenPrefix]: the run of
/// base64url characters there, its payload, decodes, unpadded, to a JSON object, and a `.` and a
/// signature of one base64url character at least follow it.
bool isSessionTokenAt(String line, int start) {
  var end = start;
  while (end < line.length && _isBase64Url(line.codeUnitAt(end))) {
    end += 1;
  }
  if (end == start || end + 1 >= line.length) return false;
  if (line[end] != '.' || !_isBase64Url(line.codeUnitAt(end + 1))) {
    return false;
  }
  try {
    final payload = base64Url.decode(
      base64Url.normalize(line.substring(start, end)),
    );
    return jsonDecode(utf8.decode(payload)) is Map<String, Object?>;
  } on FormatException {
    return false;
  }
}

/// Whether [unit] is a character of base64url's alphabet: a letter, a digit, `-` or `_`.
bool _isBase64Url(int unit) =>
    (unit >= 0x61 && unit <= 0x7a) ||
    (unit >= 0x41 && unit <= 0x5a) ||
    (unit >= 0x30 && unit <= 0x39) ||
    unit == 0x2d ||
    unit == 0x5f;

/// What this SDK's gates read of the contract's `sdk/trail.yaml`: the scenario's [version], the
/// [sdks] that ship Trail, the ids of its [steps], and the placeholder each setting is compiled in
/// as in the build the size gate measures, [measured].
typedef TrailScenario = ({
  int version,
  List<String> sdks,
  List<String> steps,
  Map<String, String> measured,
});

/// The scenario `sdk/trail.yaml` describes, read from its [text]: a positive whole `version`, the
/// `sdks`, each `steps` entry's `id`, `trail.` and a kebab-case name, unique, and `measured`, each
/// setting's placeholder.
///
/// Throws a [FormatException] for a document of any other shape, since a scenario misread would
/// hold the app to nothing.
TrailScenario readTrailScenario(String text) {
  final Object? document;
  try {
    document = loadYaml(text);
  } on YamlException catch (error) {
    throw FormatException('does not read as YAML: ${error.message}');
  }
  final (version, sdks, steps, measured) = switch (document) {
    {
      'version': final int version,
      'sdks': final List<Object?> sdks,
      'steps': final List<Object?> steps,
      'measured': final Map<Object?, Object?> measured,
    } =>
      (version, sdks, steps, measured),
    _ => throw const FormatException(
      'holds no `version`, `sdks`, `steps` and `measured`',
    ),
  };
  if (version < 1) throw FormatException('`version` $version is no version');
  final ids = <String>[];
  for (final (index, step) in steps.indexed) {
    final id = switch (step) {
      {'id': final String id, 'does': final String _} => id,
      _ => throw FormatException(
        'step ${index + 1} is no mapping of an `id` and what it `does`',
      ),
    };
    if (!RegExp(r'^trail\.[a-z][a-z0-9]*(-[a-z0-9]+)*$').hasMatch(id)) {
      throw FormatException(
        '`$id` is no step id, `trail.` and a kebab-case name',
      );
    }
    if (ids.contains(id)) throw FormatException('`$id` is listed twice');
    ids.add(id);
  }
  return (
    version: version,
    sdks: [for (final sdk in sdks) '$sdk'],
    steps: ids,
    measured: {
      for (final MapEntry(:key, :value) in measured.entries) '$key': '$value',
    },
  );
}

/// One marker as a scan reads it: the step id it names, where it stands.
typedef TrailMarker = ({String id, String path, int line});

/// Every marker of [text], printed as [path].
List<TrailMarker> trailMarkersIn(String text, String path) => [
  for (final (index, line) in const LineSplitter().convert(text).indexed)
    for (final match in trailMarker.allMatches(line))
      (id: match[1] ?? '', path: path, line: index + 1),
];

/// One value shaped as a credential: the kind [credentialKinds] names it, the [shape] it stands
/// in, [keyShapeWords] or [sessionTokenShapeWords], and where it stands.
typedef CredentialShape = ({String kind, String shape, String path, int line});

/// Every value of [text], printed as [path], shaped as a key or a session token in either shape
/// the contract's `sdk/SPEC.md` gives one: a credential's prefix and 32 lowercase hex characters
/// ([credentialShape]), its §1's, and a session token as a studio host reads one
/// ([isSessionTokenAt]), its studio section's, each told once where it stands.
List<CredentialShape> credentialShapesIn(String text, String path) {
  final found = <CredentialShape>[];
  for (final (index, line) in const LineSplitter().convert(text).indexed) {
    final keys = <int>{};
    for (final match in credentialShape.allMatches(line)) {
      keys.add(match.start);
      found.add((
        kind: credentialKinds[match[1]] ?? 'a credential',
        shape: keyShapeWords,
        path: path,
        line: index + 1,
      ));
    }
    for (
      var at = line.indexOf(sessionTokenPrefix);
      at >= 0;
      at = line.indexOf(sessionTokenPrefix, at + 1)
    ) {
      if (keys.contains(at) ||
          !isSessionTokenAt(line, at + sessionTokenPrefix.length)) {
        continue;
      }
      found.add((
        kind: 'a session token',
        shape: sessionTokenShapeWords,
        path: path,
        line: index + 1,
      ));
    }
  }
  return found;
}

/// Whether the file at [path] is one git ignores under the root's `.gitignore` that holds a
/// developer's own settings, `.env` and `.env.*` but `.env.example`, which is committed: its key
/// is the developer's, and no gate reads it.
bool isOwnSettings(String path) {
  final name = p.posix.basename(path);
  return (name == '.env' || name.startsWith('.env.')) && name != '.env.example';
}

/// The directories a build writes under an app, which git ignores and the gate never reads: the
/// ones no gate reads ([skippedDirectories]: Dart's `.dart_tool/`, Flutter's `build/`, Gradle's
/// `.gradle/` and Kotlin's `.kotlin/`, CocoaPods' `Pods/`, `.symlinks/` and `ephemeral/`, Xcode's
/// `DerivedData/`), and Android's native `.cxx/` and captures, Swift Package Manager's `.build/`
/// and `.swiftpm/`, and Xcode's per-user `xcuserdata/`.
const Set<String> buildOutputDirectories = {
  ...skippedDirectories,
  '.cxx',
  '.build',
  '.swiftpm',
  'captures',
  'xcuserdata',
};

/// The files Flutter and the platforms' tools write beside an app's sources each time it is
/// resolved or built, which git ignores and the gate never reads: Flutter's plugin lists, the
/// resolution's lock, the Android SDK's path, the Xcode settings and environment that carry a
/// build's defines, Gradle's wrapper, and the plugin registrants.
const Set<String> buildOutputFiles = {
  '.flutter-plugins',
  '.flutter-plugins-dependencies',
  '.last_build_id',
  'Generated.xcconfig',
  'flutter_export_environment.sh',
  'gradle-wrapper.jar',
  'gradlew',
  'gradlew.bat',
  'local.properties',
  'pubspec.lock',
};

/// Whether the file at [path] is what a build wrote rather than what git commits: a file under one
/// of [buildOutputDirectories], one of [buildOutputFiles], or a plugin registrant.
bool isBuildOutput(String path) {
  final segments = p.posix.split(path);
  if (segments.take(segments.length - 1).any(buildOutputDirectories.contains)) {
    return true;
  }
  final name = segments.last;
  return buildOutputFiles.contains(name) ||
      name.startsWith('GeneratedPluginRegistrant.');
}

/// Holds the examples to the contract's Trail scenario (SPEC.md section 7): [scenario] is
/// `sdk/trail.yaml` as [readTrailScenario] reads it, `null` where the checkout is absent, read
/// from [contract], as a finding names it; [demoItinerary] is the contract's
/// `sdk/trail/itinerary.json`, `null` where it is absent.
///
/// It fails on a step the scenario lists for this SDK that no marker under [trailApp] or
/// [trailSessionServer] names, on a marker that names no step, on a value shaped as a key or a
/// session token, in either shape [credentialShapesIn] reads, in any file under
/// [examplesDirectory] git commits, a developer's own settings
/// ([isOwnSettings]) and the builds' output ([isBuildOutput]) never read, as the contract's key
/// rule reads committed files alone, on a copy of the demo itinerary that differs from the
/// contract's by a byte,
/// and on a missing [examplesLicence]. Where [scenario] is `null`, the markers and the copy are not
/// read, and [absent] is the finding the absence is, where the run requires the checkout.
GateReport checkTrailScenario(
  Workspace workspace, {
  required TrailScenario? scenario,
  required List<int>? demoItinerary,
  String contract = '../schemas/sdk/trail.yaml',
  Finding? absent,
}) {
  final findings = <Finding>[?absent];
  final notes = <String>[];
  String relative(String file) => workspace.relative(file);

  // Every marker under the app and the session server.
  final marked = [
    for (final package in [trailApp, trailSessionServer])
      for (final file in filesUnder(
        p.join(workspace.root, package),
        extensions: markedExtensions,
      ))
        file,
  ]..sort();
  final markers = [
    for (final file in marked)
      ...trailMarkersIn(File(file).readAsStringSync(), relative(file)),
  ];

  // Every file under the examples, for a credential's shape.
  final read = <String>[];
  final skipped = <String>[];
  for (final file in _everyFileUnder(
    p.join(workspace.root, examplesDirectory),
  )) {
    final path = relative(file);
    if (isBuildOutput(path)) continue;
    if (isOwnSettings(path)) {
      skipped.add(path);
      continue;
    }
    read.add(path);
    final text = latin1.decode(File(file).readAsBytesSync());
    for (final shape in credentialShapesIn(text, path)) {
      findings.add(
        Finding(
          shape.path,
          'holds a value shaped as ${shape.kind}, ${shape.shape}: no credential is ever '
          'committed, so read it from the environment and put a placeholder that is no '
          'credential here',
          line: shape.line,
        ),
      );
    }
  }
  for (final path in skipped) {
    notes.add(
      '$path is your own settings, which git ignores, so it is not read for a credential\'s shape',
    );
  }

  // The examples' licence.
  if (!File(p.join(workspace.root, examplesLicence)).existsSync()) {
    findings.add(
      Finding(
        examplesLicence,
        'the examples\' licence is missing: copy sdk-typescript\'s $examplesLicence, the MIT '
        'licence a developer copies an example under',
      ),
    );
  }

  if (scenario == null) {
    notes.add(
      'the contract\'s sdk/trail.yaml is absent, so no step is held to a marker and the demo '
      'itinerary\'s copy is not compared',
    );
    return GateReport(
      gate: 'lint:trail',
      checked:
          '${read.length} files under $examplesDirectory/ read for a credential\'s shape, and the '
          'examples\' licence',
      findings: findings,
      notes: notes,
    );
  }

  // The steps and the markers.
  final ours = scenario.sdks.contains(trailSdk);
  if (!ours) {
    notes.add(
      'sdk/trail.yaml lists no `$trailSdk` among its sdks, so no step is held to a marker',
    );
  }
  final named = {for (final marker in markers) marker.id};
  if (ours) {
    for (final step in scenario.steps) {
      if (named.contains(step)) continue;
      findings.add(
        Finding(
          contract,
          '`$step` is a step no `// trail: $step` comment marks under $trailApp or '
          '$trailSessionServer: mark the code that does it',
        ),
      );
    }
  }
  for (final marker in markers) {
    if (scenario.steps.contains(marker.id)) continue;
    findings.add(
      Finding(
        marker.path,
        'marks `${marker.id}`, which sdk/trail.yaml lists no step of: name a step it lists, '
        '${scenario.steps.join(', ')}',
        line: marker.line,
      ),
    );
  }

  // The demo itinerary's copy.
  final copy = File(p.join(workspace.root, trailItineraryCopy));
  if (demoItinerary == null) {
    findings.add(
      Finding(
        contract,
        'the contract holds no sdk/trail/itinerary.json beside sdk/trail.yaml to hold '
        '$trailItineraryCopy to',
      ),
    );
  } else if (!copy.existsSync()) {
    findings.add(
      Finding(
        trailItineraryCopy,
        'the demo itinerary is missing: copy the contract\'s sdk/trail/itinerary.json here, byte '
        'for byte',
      ),
    );
  } else if (!const ListEquality<int>().equals(
    copy.readAsBytesSync(),
    demoItinerary,
  )) {
    findings.add(
      Finding(
        trailItineraryCopy,
        'differs from the contract\'s sdk/trail/itinerary.json: copy it byte for byte, never '
        'edited, since the journey\'s waypoints and its arrival are read off the contract\'s',
      ),
    );
  }

  return GateReport(
    gate: 'lint:trail',
    checked:
        '${ours ? scenario.steps.length : 0} steps of sdk/trail.yaml version '
        '${scenario.version} held to ${markers.length} markers in ${marked.length} files, '
        '${read.length} files under $examplesDirectory/ read for a credential\'s shape, the demo '
        'itinerary\'s copy and the examples\' licence',
    findings: findings,
    notes: notes,
  );
}

/// Every file under [directory], absolute and sorted, leaving out [buildOutputDirectories].
///
/// An absent directory holds none.
List<String> _everyFileUnder(String directory) {
  final root = Directory(directory);
  if (!root.existsSync()) return const [];
  final found = <String>[];
  void walk(Directory current) {
    for (final entry in current.listSync(followLinks: false)) {
      final name = p.basename(entry.path);
      if (entry is Directory) {
        if (!buildOutputDirectories.contains(name)) walk(entry);
      } else if (entry is File) {
        found.add(p.normalize(entry.path));
      }
    }
  }

  walk(root);
  return found..sort();
}
