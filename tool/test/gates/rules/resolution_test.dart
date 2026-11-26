import 'package:mountaya_tool/src/gates/rules/resolution.dart';
import 'package:test/test.dart';

Map<String, Object?> _deps(
  Map<String, List<String>> roots,
  Map<String, List<String>> others,
) => {
  'packages': [
    for (final entry in roots.entries)
      {
        'name': entry.key,
        'kind': 'root',
        'directDependencies': entry.value,
        'dependencies': [...entry.value, 'test'],
      },
    for (final entry in others.entries)
      {'name': entry.key, 'kind': 'transitive', 'dependencies': entry.value},
  ],
};

const _pureLock = '''
packages:
  mountaya_admin:
    source: path
  mountaya_client:
    source: path
  mountaya_geo:
    source: path
sdks:
  dart: ">=3.10.0 <4.0.0"
''';

void main() {
  test('a clean graph and a pure lock pass', () {
    final report = checkResolution(
      deps: _deps(
        {
          'mountaya_client': ['http'],
          'mountaya_geo': ['mountaya_client', 'intl'],
          'mountaya_admin': ['mountaya_client', 'crypto'],
          'mountaya_elements_flutter': [
            'flutter',
            'maplibre_gl',
            'mountaya_geo',
          ],
          'mountaya_navigation_flutter': ['flutter', 'mountaya_geo'],
        },
        {
          'http': [],
          'intl': [],
          'crypto': [],
          'flutter': ['sky_engine'],
          'sky_engine': [],
          'maplibre_gl': ['flutter'],
          'test': [],
        },
      ),
      pureLock: _pureLock,
    );
    expect(report.findings, isEmpty);
  });

  test('refuses Flutter reached from a pure package, maplibre_gl from navigation, and elements to navigation', () {
    final report = checkResolution(
      deps: _deps(
        {
          'mountaya_client': ['bridge'],
          'mountaya_geo': ['mountaya_client'],
          'mountaya_admin': ['mountaya_client'],
          'mountaya_elements_flutter': [
            'flutter',
            'mountaya_navigation_flutter',
          ],
          'mountaya_navigation_flutter': ['flutter', 'maplibre_gl'],
        },
        {
          'bridge': ['flutter'],
          'flutter': [],
          'maplibre_gl': [],
        },
      ),
      pureLock: '$_pureLock  flutter:\n    source: sdk\n',
    );
    final findings = [for (final finding in report.findings) '$finding'];
    expect(
      findings,
      contains(
        contains(
          'taking `mountaya_client` would resolve Flutter: mountaya_client → bridge → flutter',
        ),
      ),
    );
    expect(
      findings,
      contains(contains('taking `mountaya_geo` would resolve Flutter')),
    );
    expect(
      findings,
      contains(contains('`mountaya_navigation_flutter` reaches maplibre_gl')),
    );
    expect(
      findings,
      contains(contains('the elements package reaches the navigation plugin')),
    );
  });

  test('a pure package\'s dev dependencies are not followed, and a missing lock is a finding', () {
    final report = checkResolution(
      deps: _deps(
        {
          'mountaya_client': [],
          'mountaya_geo': ['mountaya_client'],
          'mountaya_admin': ['mountaya_client'],
        },
        {'test': []},
      ),
      pureLock: null,
    );
    expect(
      [for (final finding in report.findings) '$finding'],
      [contains('the pure consumer has not been resolved')],
    );
  });

  test('refuses a path to the admin unit from another package, Flutter reached from it, and a pure '
      'resolution without it', () {
    final report = checkResolution(
      deps: _deps(
        {
          'mountaya_client': [],
          'mountaya_geo': ['mountaya_client'],
          'mountaya_admin': ['mountaya_client', 'admin_ui'],
          'mountaya_elements_flutter': ['flutter', 'mountaya_geo', 'helper'],
          'mountaya_navigation_flutter': ['flutter', 'mountaya_geo'],
          'mountaya_tool': ['mountaya_admin'],
        },
        {
          'admin_ui': ['flutter'],
          'helper': ['mountaya_admin'],
          'flutter': [],
        },
      ),
      pureLock: _pureLock.replaceFirst(
        '  mountaya_admin:\n    source: path\n',
        '',
      ),
    );
    final findings = [for (final finding in report.findings) '$finding'];
    expect(
      findings,
      contains(
        contains(
          '`mountaya_elements_flutter` reaches the admin unit, which an app links only where '
          'it names it: mountaya_elements_flutter → helper → mountaya_admin',
        ),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          'taking `mountaya_admin` would resolve Flutter: mountaya_admin → admin_ui → flutter',
        ),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          "the pure consumer's own resolution holds no `mountaya_admin`",
        ),
      ),
    );
    expect(findings, isNot(contains(contains('`mountaya_tool` reaches'))));
  });

  test('pathBetween finds the shortest path', () {
    expect(
      pathBetween(
        {
          'a': {'b', 'c'},
          'b': {'d'},
          'c': {'d'},
        },
        'a',
        'd',
      ),
      ['a', 'b', 'd'],
    );
    expect(
      pathBetween(
        {
          'a': {'b'},
        },
        'a',
        'z',
      ),
      isNull,
    );
  });
}
