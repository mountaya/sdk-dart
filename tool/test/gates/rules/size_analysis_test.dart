import 'dart:convert';
import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/app_size.dart';
import 'package:mountaya_tool/src/gates/rules/size_analysis.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A miniature of the summary `--analyze-size` writes, in `size/` beside this test: the build's
/// files with the Dart AOT snapshot's treemap under its node.
Object? _analysis(String name) => jsonDecode(
  File(p.join('test', 'gates', 'rules', 'size', name)).readAsStringSync(),
);

const _sdk = [
  'mountaya_client',
  'mountaya_geo',
  'mountaya_navigation_flutter',
  'mountaya_elements_flutter',
];

/// What the SDK brings into the miniature apps, with the versions resolved.
const Map<String, String> _brought = {
  'intl': '0.20.3',
  'maplibre_gl': '0.28.0',
  'timezone': '0.11.2',
};

/// One package as `dart pub deps --json` reports it.
Map<String, Object?> _package(
  String name,
  List<String> dependencies, {
  String kind = 'transitive',
  String source = 'hosted',
  List<String>? direct,
}) => {
  'name': name,
  'version': '1.0.${name.length}',
  'kind': kind,
  'source': source,
  'dependencies': dependencies,
  'directDependencies': ?direct,
};

void main() {
  test('reads an APK\'s Dart AOT snapshot package by package', () {
    final snapshot = readSnapshotBytes(_analysis('apk_analysis.json'));
    expect(snapshot.packages, {
      'mountaya_geo': 6000,
      'mountaya_client': 5000,
      'mountaya_elements_flutter': 44000,
      'mountaya_consumer_app': 700,
      'maplibre_gl': 20000,
      'intl': 10000,
      'flutter': 500000,
    });
    // Every leaf under the snapshot's node, dart:core's and the stubs' included, and none of the
    // compressed sizes the files around it carry.
    expect(snapshot.total, 935700);
  });

  test(
    'the SDK\'s share is the published packages\', the app\'s own left out',
    () {
      final size = measureAppSize(
        readSnapshotBytes(_analysis('apk_analysis.json')),
        sdkPackages: _sdk,
        brought: _brought,
        flutter: '3.50.1',
        scenario: 1,
      );
      expect(size.packages, {
        'mountaya_client': 5000,
        'mountaya_elements_flutter': 44000,
        'mountaya_geo': 6000,
        'mountaya_navigation_flutter': 0,
      });
      expect(size.sdk, 55000);
      expect(size.shares, {
        'mountaya_client': 5000,
        'mountaya_elements_flutter': 44000,
        'mountaya_geo': 6000,
        'mountaya_navigation_flutter': 0,
        'intl': 10000,
        'maplibre_gl': 20000,
        'timezone': 0,
      });
      expect(size.brought['intl'], (version: '0.20.3', bytes: 10000));
      expect(size.snapshot, 935700);
      expect(size.flutter, '3.50.1');
      expect(size.scenario, 1);
    },
  );

  test('reads an iOS app\'s snapshot under its framework', () {
    final size = measureAppSize(
      readSnapshotBytes(_analysis('ios_analysis.json')),
      sdkPackages: _sdk,
      brought: _brought,
      flutter: '3.50.1',
      scenario: 1,
    );
    expect(size.sdk, 10000);
    expect(size.brought, {
      'intl': (version: '0.20.3', bytes: 0),
      'maplibre_gl': (version: '0.28.0', bytes: 0),
      'timezone': (version: '0.11.2', bytes: 450000),
    });
    expect(size.snapshot, 860000);
  });

  test('refuses an analysis that holds no Dart AOT snapshot', () {
    expect(
      () => readSnapshotBytes({
        'n': 'Root',
        'value': 3,
        'children': [
          {'n': 'lib', 'value': 3},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('no analysis of a release build'),
        ),
      ),
    );
    expect(() => readSnapshotBytes(null), throwsFormatException);
  });

  test('reads the platform from the type Flutter writes', () {
    expect(
      platformOfAnalysis(_analysis('apk_analysis.json')),
      SizePlatform.android,
    );
    expect(
      platformOfAnalysis(_analysis('ios_analysis.json')),
      SizePlatform.ios,
    );
    expect(platformOfAnalysis({'type': 'linux'}), isNull);
    expect(platformOfAnalysis([]), isNull);
  });

  test('reads the summary\'s path from the line Flutter prints', () {
    expect(
      analysisPathIn(
        'A summary of your APK analysis can be found at: '
        '/home/me/.flutter-devtools/apk-code-size-analysis_01.json',
      ),
      '/home/me/.flutter-devtools/apk-code-size-analysis_01.json',
    );
    expect(
      analysisPathIn(
        'A summary of your iOS bundle analysis can be found at: '
        '/Users/me/.flutter-devtools/ios-code-size-analysis_02.json\r',
      ),
      '/Users/me/.flutter-devtools/ios-code-size-analysis_02.json',
    );
    expect(
      analysisPathIn(
        '\x1B[1mA summary of your APK analysis can be found at: /tmp/a.json\x1B[0m',
      ),
      '/tmp/a.json',
    );
    expect(
      analysisPathIn('Running Gradle task \'assembleRelease\'...'),
      isNull,
    );
  });

  test('each platform builds Trail in release with the size analysis, the '
      'scenario\'s placeholders compiled in', () {
    const measured = {
      'MOUNTAYA_PUBLISHABLE_KEY': 'pk_size_gate',
      'MOUNTAYA_SESSION_URL': 'https://size-gate.invalid/session',
    };
    expect(
      SizePlatform.android.commandWith(measured),
      'flutter build apk --release --target-platform android-arm64 --analyze-size '
      '--dart-define=MOUNTAYA_PUBLISHABLE_KEY=pk_size_gate '
      '--dart-define=MOUNTAYA_SESSION_URL=https://size-gate.invalid/session',
    );
    expect(
      SizePlatform.ios.commandWith(const {}),
      'flutter build ios --release --no-codesign --analyze-size',
    );
    expect(measuredApp, 'examples/trail');
    expect(SizePlatform.android.baselinePath, 'tool/size/android.json');
    expect(SizePlatform.ios.baselinePath, 'tool/size/ios.json');
  });

  test('the SDK brings what its packages reach and the app does not, '
      'Flutter\'s own and the app\'s dev dependencies aside', () {
    final deps = {
      'root': 'trail',
      'packages': [
        _package(
          'trail',
          [
            'flutter',
            'mountaya_geo',
            'mountaya_elements_flutter',
            'flutter_test',
          ],
          kind: 'root',
          direct: ['flutter', 'mountaya_geo', 'mountaya_elements_flutter'],
        ),
        _package(
          'flutter',
          ['meta', 'sky_engine'],
          kind: 'direct',
          source: 'sdk',
        ),
        _package('sky_engine', [], source: 'sdk'),
        _package('meta', []),
        _package(
          'flutter_test',
          ['flutter', 'matcher'],
          kind: 'dev',
          source: 'sdk',
        ),
        _package('matcher', ['meta']),
        _package('mountaya_geo', [
          'mountaya_client',
          'intl',
          'meta',
        ], kind: 'direct'),
        _package('mountaya_client', ['http', 'meta']),
        _package('http', ['http_parser']),
        _package('http_parser', []),
        _package('intl', []),
        _package('mountaya_elements_flutter', [
          'flutter',
          'mountaya_geo',
          'maplibre_gl',
        ], kind: 'direct'),
        _package('maplibre_gl', ['flutter', 'maplibre_gl_web']),
        _package('maplibre_gl_web', ['flutter_web_plugins']),
        _package('flutter_web_plugins', ['flutter'], source: 'sdk'),
      ],
    };
    final brought = broughtBySdk(
      deps,
      sdkPackages: {
        'mountaya_client',
        'mountaya_geo',
        'mountaya_admin',
        'mountaya_elements_flutter',
      },
    );
    expect(brought.keys, [
      'http',
      'http_parser',
      'intl',
      'maplibre_gl',
      'maplibre_gl_web',
    ]);
    expect(brought['intl'], '1.0.4');
  });
}
