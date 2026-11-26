import 'dart:convert';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/rules/trail_scenario.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

/// A scenario as the contract writes one, with [steps] and [sdks].
String _scenario({
  List<String> steps = const ['trail.client', 'trail.session'],
  List<String> sdks = const ['dart', 'swift', 'kotlin'],
  int version = 1,
}) => [
  'version: $version',
  'sdks: [${sdks.join(', ')}]',
  'steps:',
  for (final step in steps) ...[
    '  - id: $step',
    '    does: >-',
    '      What $step does, in one sentence.',
  ],
  'measured:',
  '  MOUNTAYA_PUBLISHABLE_KEY: pk_size_gate',
  '  MOUNTAYA_SESSION_URL: https://size-gate.invalid/session',
].join('\n');

/// The contract's demo itinerary in these tests.
const String _demo = '{"id": "demo"}\n';

/// Built from parts, so this file holds no value shaped as a key: 32 lowercase hex characters.
final String _hex = '0123456789abcdef' * 2;

/// A session token in the shape the contract's `sdk/SPEC.md` gives one where a studio host reads
/// it, built from its parts as the test runs, so this file holds none: `sess_`, [payload] as
/// unpadded base64url, a `.` and a signature.
String _token(String payload) =>
    'sess_${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}'
    '.c2lnbmF0dXJl';

/// The examples of a passing tree, each file by its path, [files] standing over them.
Map<String, String> _examples([Map<String, String> files = const {}]) => {
  'examples/LICENSE': 'MIT License',
  'examples/trail/pubspec.yaml': 'name: mountaya_trail',
  'examples/trail/lib/main.dart': '// trail: trail.client\nvoid main() {}\n',
  'examples/trail/assets/itinerary.json': _demo,
  'examples/trail_session/pubspec.yaml': 'name: mountaya_trail_session',
  'examples/trail_session/lib/trail_session.dart':
      '// trail: trail.session\nvoid serve() {}\n',
  ...files,
};

/// What [report] found, each as the gate prints it.
List<String> _found(GateReport report) => [
  for (final finding in report.findings) finding.toString(),
];

GateReport _check(
  Map<String, String> files, {
  TrailScenario? scenario,
  bool absent = false,
}) => checkTrailScenario(
  fakeWorkspace({'packages/mountaya_geo': purePubspec('mountaya_geo')}, files),
  scenario: absent ? null : scenario ?? readTrailScenario(_scenario()),
  demoItinerary: absent ? null : utf8.encode(_demo),
);

void main() {
  group('the scenario', () {
    test('reads its version, its sdks, its steps and its placeholders', () {
      final scenario = readTrailScenario(_scenario());
      expect(scenario.version, 1);
      expect(scenario.sdks, contains(trailSdk));
      expect(scenario.steps, ['trail.client', 'trail.session']);
      expect(scenario.measured, {
        'MOUNTAYA_PUBLISHABLE_KEY': 'pk_size_gate',
        'MOUNTAYA_SESSION_URL': 'https://size-gate.invalid/session',
      });
    });

    test('refuses a document of any other shape, which would hold the app to '
        'nothing', () {
      Matcher refused(String reason) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(reason),
        ),
      );
      expect(
        () => readTrailScenario('version: [oops'),
        refused('does not read as YAML'),
      );
      expect(
        () => readTrailScenario('version: 1\nsdks: [dart]\n'),
        refused('holds no `version`, `sdks`, `steps` and `measured`'),
      );
      expect(
        () => readTrailScenario(_scenario(version: 0)),
        refused('is no version'),
      );
      expect(
        () => readTrailScenario(_scenario(steps: ['client'])),
        refused('`client` is no step id'),
      );
      expect(
        () => readTrailScenario(_scenario(steps: ['trail.map', 'trail.map'])),
        refused('`trail.map` is listed twice'),
      );
      expect(
        () => readTrailScenario(
          _scenario().replaceFirst(
            '    does: >-\n      What',
            '    said: >-\n      What',
          ),
        ),
        refused('step 1 is no mapping'),
      );
    });
  });

  test('passes a tree that marks every step, holds no key and copies the demo '
      'and the licence', () {
    final report = _check(_examples());
    expect(report.findings, isEmpty);
    expect(report.checked, startsWith('2 steps of sdk/trail.yaml version 1'));
  });

  test('fails a step no marker names, under the app or the session server', () {
    final report = _check(
      _examples({
        'examples/trail_session/lib/trail_session.dart': 'void serve() {}\n',
      }),
    );
    expect(_found(report), [
      startsWith(
        '../schemas/sdk/trail.yaml: `trail.session` is a step no `// trail: trail.session` '
        'comment marks',
      ),
    ]);
  });

  test(
    'fails a marker naming no step, in the Dart, the Swift or the Kotlin',
    () {
      final report = _check(
        _examples({
          'examples/trail/ios/Runner/AppDelegate.swift': 'import UIKit\n\n// trail: trail.notification\nfinal class AppDelegate {}\n',
          'examples/trail/lib/screen.dart':
              'void draw() {} // trail: trail.mapp\n',
        }),
      );
      expect(_found(report), [
        startsWith(
          'examples/trail/ios/Runner/AppDelegate.swift:3: marks `trail.notification`, which '
          'sdk/trail.yaml lists no step of',
        ),
        startsWith(
          'examples/trail/lib/screen.dart:1: marks `trail.mapp`, which sdk/trail.yaml lists no '
          'step of',
        ),
      ]);
    },
  );

  test('fails a value shaped as a key or a session token anywhere under the '
      'examples, never quoting it, and reads no developer\'s own settings', () {
    final report = _check(
      _examples({
        'examples/trail/lib/settings.dart': "const key = 'pk_$_hex';\n",
        'examples/trail/.env.example': 'MOUNTAYA_PUBLISHABLE_KEY=sk_$_hex\n',
        'examples/trail_session/test/server_test.dart':
            "const token = 'sess_$_hex';\n",
        'examples/README.md': 'export MOUNTAYA_SECRET_KEY=sk_${_hex}0\n',
        'examples/trail/.env': 'MOUNTAYA_PUBLISHABLE_KEY=pk_$_hex\n',
        'examples/trail/.env.local': 'MOUNTAYA_PUBLISHABLE_KEY=pk_$_hex\n',
        'examples/trail/build/app.dill': 'pk_$_hex',
      }),
    );
    expect(_found(report), [
      startsWith('examples/README.md:1: holds a value shaped as a secret key'),
      startsWith(
        'examples/trail/.env.example:1: holds a value shaped as a secret key',
      ),
      startsWith(
        'examples/trail/lib/settings.dart:1: holds a value shaped as a publishable key',
      ),
      startsWith(
        'examples/trail_session/test/server_test.dart:1: holds a value shaped as a session '
        'token',
      ),
    ]);
    for (final finding in report.findings) {
      expect(finding.message, isNot(contains(_hex)));
    }
    expect(report.notes, [
      startsWith('examples/trail/.env is your own settings'),
      startsWith('examples/trail/.env.local is your own settings'),
    ]);
    // A prefix with fewer hex characters, or capitals, is no key's shape.
    expect(
      credentialShapesIn('pk_size_gate sk_${_hex.substring(1)}', 'x'),
      isEmpty,
    );
    expect(credentialShapesIn('pk_${_hex.toUpperCase()}', 'x'), isEmpty);
  });

  test('fails a session token in the shape a studio host reads, `sess_`, a '
      'base64url JSON payload, a `.` and a signature, never quoting it, and '
      'reads no developer\'s own settings', () {
    final api = _token('{"surface":"api"}');
    final studio = _token('{"surface":"studio-embedded","sub":"usr_7a4e"}');
    final report = _check(
      _examples({
        'examples/trail/lib/settings.dart': "const token = '$api';\n",
        'examples/README.md': 'curl -H "X-Session-Token: $studio" …\n',
        'examples/trail_session/test/server_test.dart':
            '// first line\nfinal header = {"X-Session-Token": "x$api"};\n',
        'examples/trail/.env': 'MOUNTAYA_SESSION_TOKEN=$api\n',
      }),
    );
    expect(_found(report), [
      'examples/README.md:1: holds a value shaped as a session token, `sess_`, a payload of '
          'unpadded base64url JSON, a `.` and a signature: no credential is ever committed, so '
          'read it from the environment and put a placeholder that is no credential here',
      startsWith(
        'examples/trail/lib/settings.dart:1: holds a value shaped as a session token, `sess_`',
      ),
      startsWith(
        'examples/trail_session/test/server_test.dart:2: holds a value shaped as a session '
        'token, `sess_`',
      ),
    ]);
    for (final finding in report.findings) {
      expect(finding.message, isNot(contains(api.substring(5, 20))));
      expect(finding.message, isNot(contains(studio.substring(5, 20))));
    }
    expect(report.notes, [
      startsWith('examples/trail/.env is your own settings'),
    ]);
    // One value is told once, in the shape it stands in.
    expect(credentialShapesIn('$api $api', 'x'), hasLength(2));
    expect(credentialShapesIn('sess_$_hex', 'x').single.shape, keyShapeWords);
    expect(credentialShapesIn(api, 'x').single.shape, sessionTokenShapeWords);
  });

  test('a stand-in, a placeholder, or a payload that is no JSON object or '
      'carries no signature, is shaped as no session token', () {
    final api = _token('{"surface":"api"}');
    final unsigned = api.substring(0, api.lastIndexOf('.'));
    for (final text in [
      'sess_trail.session',
      'sess_trail_test',
      'sess_bm90.c2ln',
      _token('[1, 2]'),
      _token('"surface"'),
      unsigned,
      '$unsigned.',
      '$unsigned. sig',
      'sess_.c2ln',
      'sess_',
      'SESS_${api.substring(5)}',
    ]) {
      expect(credentialShapesIn(text, 'x'), isEmpty, reason: text);
    }
    expect(isSessionTokenAt(api, 'sess_'.length), isTrue);
    expect(isSessionTokenAt(api, 0), isFalse);
  });

  test(
    'reads committed files alone: a developer\'s own settings and every '
    'build output are never read, so a key a developer sets fails nothing',
    () {
      final key = 'MOUNTAYA_PUBLISHABLE_KEY=pk_$_hex\n';
      final report = _check(
        _examples({
          'examples/trail/.env': key,
          'examples/trail/build/app.dill': key,
          'examples/trail/.dart_tool/package_config.json': key,
          'examples/trail/pubspec.lock': key,
          'examples/trail/.flutter-plugins-dependencies': key,
          'examples/trail/ios/Flutter/Generated.xcconfig': key,
          'examples/trail/ios/Flutter/flutter_export_environment.sh': key,
          'examples/trail/ios/Flutter/ephemeral/flutter_lldbinit': key,
          'examples/trail/ios/Pods/Manifest.lock': key,
          'examples/trail/ios/.build/checkouts/x': key,
          'examples/trail/ios/Runner.xcodeproj/xcuserdata/me.xcuserdatad/x':
              key,
          'examples/trail/ios/Runner/GeneratedPluginRegistrant.m': key,
          'examples/trail/android/local.properties': key,
          'examples/trail/android/.gradle/9.5.0/x': key,
          'examples/trail/android/app/.cxx/x': key,
          'examples/trail/android/gradlew': key,
        }),
      );
      expect(report.findings, isEmpty);
      expect(report.notes, [
        startsWith('examples/trail/.env is your own settings'),
      ]);
      expect(
        isBuildOutput('examples/trail/ios/Flutter/Generated.xcconfig'),
        isTrue,
      );
      expect(
        isBuildOutput('examples/trail/android/app/.cxx/arm64/x.json'),
        isTrue,
      );
      expect(isBuildOutput('examples/trail/lib/main.dart'), isFalse);
      expect(
        isBuildOutput('examples/trail/ios/Runner/AppDelegate.swift'),
        isFalse,
      );
      expect(isOwnSettings('examples/trail/.env.example'), isFalse);
    },
  );

  test(
    'fails a copy of the demo itinerary that differs by a byte, or none',
    () {
      final edited = _check(
        _examples({'examples/trail/assets/itinerary.json': '{"id": "demo"}'}),
      );
      expect(_found(edited), [
        startsWith(
          'examples/trail/assets/itinerary.json: differs from the contract\'s '
          'sdk/trail/itinerary.json',
        ),
      ]);

      final files = _examples()..remove('examples/trail/assets/itinerary.json');
      expect(_found(_check(files)), [
        startsWith(
          'examples/trail/assets/itinerary.json: the demo itinerary is missing',
        ),
      ]);
    },
  );

  test('fails a missing licence copy', () {
    final files = _examples()..remove('examples/LICENSE');
    expect(_found(_check(files)), [
      startsWith('examples/LICENSE: the examples\' licence is missing'),
    ]);
  });

  test('holds no step to a marker where the scenario lists no dart, but still '
      'refuses a marker naming no step', () {
    final report = _check(
      _examples({'examples/trail/lib/main.dart': 'void main() {}\n'}),
      scenario: readTrailScenario(_scenario(sdks: ['swift', 'kotlin'])),
    );
    expect(report.findings, isEmpty);
    expect(report.notes, [contains('lists no `dart` among its sdks')]);
  });

  test(
    'where the contract is absent, reads the keys and the licence alone',
    () {
      final report = _check(
        _examples({'examples/trail/lib/main.dart': "const k = 'pk_$_hex';\n"}),
        absent: true,
      );
      expect(_found(report), [
        startsWith(
          'examples/trail/lib/main.dart:1: holds a value shaped as a publishable key',
        ),
      ]);
      expect(report.notes, [contains('sdk/trail.yaml is absent')]);
    },
  );
}
