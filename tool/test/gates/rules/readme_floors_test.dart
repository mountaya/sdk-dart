import 'package:mountaya_tool/src/gates/rules/readme_floors.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

const _pure = 'packages/mountaya_geo';
const _plugin = 'packages/mountaya_elements_flutter';

/// A pure package's pubspec, its Dart floor [sdk].
String _purePubspec({String sdk = '^3.10.0'}) =>
    'name: mountaya_geo\nresolution: workspace\nenvironment:\n  sdk: $sdk\n';

/// A plugin's pubspec, its Dart floor [sdk] and its Flutter floor [flutter].
String _pluginPubspec({
  String sdk = '^3.12.0',
  String flutter = '">=3.44.0"',
}) => [
  'name: mountaya_elements_flutter',
  'resolution: workspace',
  'environment:',
  '  sdk: $sdk',
  '  flutter: $flutter',
  'dependencies:',
  '  flutter:',
  '    sdk: flutter',
].join('\n');

/// The plugin's native build files, each stating its floor as the real ones do.
Map<String, String> _native({
  String swiftPackage = '15.5',
  String pod = '15.5',
  String minSdk = '24',
}) => {
  '$_plugin/ios/mountaya_elements_flutter/Package.swift':
      'let package = Package(\n  platforms: [\n    .iOS("$swiftPackage")\n  ]\n)\n',
  '$_plugin/ios/mountaya_elements_flutter.podspec':
      "Pod::Spec.new do |s|\n  s.platform         = :ios, '$pod'\nend\n",
  '$_plugin/android/build.gradle.kts':
      'android {\n    defaultConfig {\n        minSdk = $minSdk\n    }\n}\n',
};

/// A README stating [rows] under the floors table's header.
String _readme(List<String> rows) => [
  '# The SDK',
  '',
  '## Install',
  '',
  '| Package | Dart | Flutter | iOS | Android |',
  '| --- | --- | --- | --- | --- |',
  ...rows,
  '',
  'A dash is no floor of the package\'s own.',
].join('\n');

const _rows = [
  '| `mountaya_geo` | 3.10 | none | none | none |',
  '| `mountaya_elements_flutter` | 3.12 | 3.44 | 15.5 | API level 24 |',
];

/// What the check finds in [readme] over a workspace of the pure package, the plugin with
/// [native] files, and a private tool package the table never names.
List<String> _found(
  String readme, {
  String? pure,
  String? plugin,
  Map<String, String>? native,
}) {
  final workspace = fakeWorkspace({
    _pure: pure ?? _purePubspec(),
    _plugin: plugin ?? _pluginPubspec(),
    'tool': 'name: mountaya_tool\npublish_to: none\n',
  }, native ?? _native());
  return [
    for (final finding in checkReadmeFloors(workspace, readme).findings)
      finding.toString(),
  ];
}

void main() {
  test('reads the table: the packages each row names, its four floors and its '
      'line, and none where no table is headed so', () {
    final rows = floorsTableIn(
      _readme([
        '| `mountaya_client`, `mountaya_admin` | 3.10 | none | none | none |',
        ..._rows,
      ]),
    );
    expect(rows, isNotNull);
    expect(
      [for (final row in rows ?? const <FloorsRow>[]) row.packages],
      [
        ['mountaya_client', 'mountaya_admin'],
        ['mountaya_geo'],
        ['mountaya_elements_flutter'],
      ],
    );
    expect(rows?.last.floors, ['3.12', '3.44', '15.5', 'API level 24']);
    expect(rows?.first.line, 7);
    expect(floorsTableIn('| Package | Dart |\n| --- | --- |\n'), isNull);
    expect(
      () => floorsTableIn(_readme(['| `mountaya_geo` | 3.10 | none |'])),
      throwsFormatException,
    );
  });

  test('reads the release a constraint admits first', () {
    expect(lowestRelease('^3.10.0'), '3.10');
    expect(lowestRelease('>=3.44.0'), '3.44');
    expect(lowestRelease('>=3.12.0 <4.0.0'), '3.12');
    expect(lowestRelease('^3.10.1'), '3.10.1');
    expect(lowestRelease('any'), isNull);
  });

  test('passes a table that states every published package\'s floors as its '
      'files state them', () {
    final workspace = fakeWorkspace({
      _pure: _purePubspec(),
      _plugin: _pluginPubspec(),
      'tool': 'name: mountaya_tool\npublish_to: none\n',
    }, _native());
    final checked = checkReadmeFloors(workspace, _readme(_rows));
    expect(checked.findings, isEmpty);
    expect(checked.held, 2);
  });

  test('fails a floor the table writes otherwise than its file, naming the '
      'file', () {
    expect(
      _found(
        _readme(_rows),
        pure: _purePubspec(sdk: '^3.11.0'),
        plugin: _pluginPubspec(flutter: '">=3.47.0"'),
        native: _native(swiftPackage: '16.0', pod: '16.0', minSdk: '26'),
      ),
      [
        'README.md:7: `mountaya_geo`\'s Dart floor is 3.11, as packages/mountaya_geo/pubspec.yaml '
            'states it, where the table writes 3.10',
        'README.md:8: `mountaya_elements_flutter`\'s Flutter floor is 3.47, as '
            'packages/mountaya_elements_flutter/pubspec.yaml states it, where the table writes '
            '3.44',
        'README.md:8: `mountaya_elements_flutter`\'s iOS floor is 16.0, as '
            'packages/mountaya_elements_flutter/ios/mountaya_elements_flutter/Package.swift and '
            'packages/mountaya_elements_flutter/ios/mountaya_elements_flutter.podspec state it, '
            'where the table writes 15.5',
        'README.md:8: `mountaya_elements_flutter`\'s Android floor is API level 26, as '
            'packages/mountaya_elements_flutter/android/build.gradle.kts states it, where the '
            'table writes API level 24',
      ],
    );
  });

  test('fails a floor a package does not state, a dash where it states one, '
      'and a cell left empty', () {
    expect(
      _found(
        _readme([
          '| `mountaya_geo` | 3.10 | 3.44 | none | none |',
          '| `mountaya_elements_flutter` | 3.12 | none | 15.5 | |',
        ]),
      ),
      [
        'README.md:7: `mountaya_geo` states no Flutter floor of its own, so its cell is none, '
            'where the table writes 3.44',
        'README.md:8: `mountaya_elements_flutter`\'s Flutter floor is 3.44, as '
            'packages/mountaya_elements_flutter/pubspec.yaml states it, where the table writes none',
        'README.md:8: `mountaya_elements_flutter`\'s Android floor is API level 24, as '
            'packages/mountaya_elements_flutter/android/build.gradle.kts states it, where the '
            'table writes nothing',
      ],
    );
  });

  test('fails a published package named in no row or in two, and a name it '
      'does not publish', () {
    expect(
      _found(
        _readme([
          '| `mountaya_geo`, `mountaya_tool` | 3.10 | none | none | none |',
          '| `mountaya_geo` | 3.10 | none | none | none |',
        ]),
      ),
      [
        'README.md:7: `mountaya_tool` is no package this repository publishes: name one of '
            'mountaya_geo, mountaya_elements_flutter',
        'README.md:8: names `mountaya_geo` in a second row: one row states a package\'s floors',
        'README.md:5: the floors table names no row for `mountaya_elements_flutter`: state its '
            'floors there',
      ],
    );
  });

  test('fails a Swift package and a pod that state two iOS floors, and a floor '
      'stated in a form it does not read', () {
    expect(_found(_readme(_rows), native: _native(pod: '14.0')), [
      startsWith(
        'README.md:8: packages/mountaya_elements_flutter/ios/mountaya_elements_flutter/'
        'Package.swift states iOS 15.5 where packages/mountaya_elements_flutter/ios/'
        'mountaya_elements_flutter.podspec states iOS 14.0: a plugin builds for one iOS',
      ),
    ]);
    expect(
      _found(
        _readme(_rows),
        native: {
          ..._native(),
          '$_plugin/android/build.gradle.kts': 'android { }\n',
        },
      ),
      [
        'README.md:8: packages/mountaya_elements_flutter/android/build.gradle.kts states its '
            'floor in no form this check reads, `minSdk = <level>`',
      ],
    );
  });

  test('fails a README that states no floors table', () {
    expect(_found('# The SDK\n\nNo table here.\n'), [
      startsWith(
        'README.md: states no floors table, headed `| Package | Dart | Flutter |',
      ),
    ]);
  });
}
