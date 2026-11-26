import 'package:mountaya_tool/src/coverage/rules/coverage.dart';
import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:test/test.dart';

const _spec = '''
## 10. Release

- **No studio layer.** Not here, so not a scope.

## 11. Deliberate divergences

- **No studio layer.** The studio is TypeScript-only.
- **No browser refusal for the secret key.** No browser target.
- **Something else.** Not a scope.
''';

void main() {
  test('reads each conformance call\'s id, and nothing commented out', () {
    expect(
      runnersIn(
        "conformance('geo.a', (c) {});\n  // conformance('geo.b', (c) {});\nconformance(\n  \"geo.c\", (c) {});",
        'x.dart',
      ),
      [(id: 'geo.a', path: 'x.dart', line: 1)],
    );
    expect(runnersIn('conformance("geo.d", (c) {});', 'y.dart'), [
      (id: 'geo.d', path: 'y.dart', line: 1),
    ]);
  });

  test('reads the bold openings of section 11 alone', () {
    expect(scopeSentences(_spec), {
      'No studio layer.',
      'No browser refusal for the secret key.',
      'Something else.',
    });
  });

  test('lists what has no runner and no scope, and refuses runners that prove nothing declared', () {
    final report = checkCoverage(
      capabilities: const {
        'geo.a': 'geo',
        'geo.b': 'geo',
        'studio.x': 'studio',
        'transport.browser.secret-key': 'transport',
      },
      runners: const [
        (id: 'geo.a', path: 'a.dart', line: 1),
        (id: 'geo.a', path: 'b.dart', line: 2),
        (id: 'geo.gone', path: 'c.dart', line: 3),
        (id: 'studio.x', path: 'd.dart', line: 4),
      ],
      spec: _spec,
    );
    expect(
      report.checked,
      '4 capabilities: 1 with a runner, 2 scoped, 1 with neither; '
      '0 published names, 0 undeclared',
    );
    expect(
      [for (final finding in report.findings) '$finding'],
      [
        contains('`geo.b` (geo) has no runner and no scope'),
        contains('b.dart:2: runs `geo.a` a second time'),
        contains('c.dart:3: runs `geo.gone`, which the registry does not name'),
        contains('d.dart:4: runs `studio.x`, which SPEC.md section 11 scopes'),
      ],
    );
  });

  test('a scope whose sentence section 11 does not hold fails', () {
    final report = checkCoverage(
      capabilities: const {},
      runners: const [],
      spec: '## 11. Deliberate divergences\n',
    );
    expect(report.findings, hasLength(2));
  });

  test(
    'refuses a name of the Dart column no baseline declares as spelled, and a '
    'column of a scope written as a list',
    () {
      final report = checkCoverage(
        capabilities: const {
          'geo.a': 'geo',
          'transport.b': 'transport',
          'studio.x': 'studio',
          'transport.browser.secret-key': 'transport',
        },
        runners: const [
          (id: 'geo.a', path: 'a.dart', line: 1),
          (id: 'transport.b', path: 'b.dart', line: 1),
        ],
        spec: _spec,
        published: const {
          'geo.a': ['haversineMeters', 'ProfileTotals', 'profileTotals'],
          'transport.b': [
            'ApiException.status',
            'ApiError.status',
            'RetryPolicy.waitBudget',
          ],
          'studio.x': ['StudioOnly'],
          'transport.browser.secret-key': [],
        },
        api: readDeclaredApi([
          '''
library package:mountaya_example/mountaya_example.dart
  final class ApiException extends MountayaException
    field int status
  final class ProfileTotals
  final class RetryPolicy
    field int maxRetries
  function double haversineMeters(List<double> a, List<double> b)
''',
        ]),
      );
      expect(
        report.checked,
        '4 capabilities: 2 with a runner, 2 scoped, 0 with neither; '
        '6 published names, 3 undeclared',
      );
      expect(
        [for (final finding in report.findings) '$finding'],
        [
          contains(
            '`geo.a` publishes `profileTotals` in its `dart` column, which no API baseline under '
            'tool/api/ declares as spelled',
          ),
          contains(
            '`studio.x` writes its `dart` column of `published` as a list, and SPEC.md section 11 '
            'scopes it ("No studio layer.")',
          ),
          contains(
            '`transport.b` publishes `ApiError.status` in its `dart` column',
          ),
          contains(
            '`transport.b` publishes `RetryPolicy.waitBudget` in its `dart` column',
          ),
          contains(
            '`transport.browser.secret-key` writes its `dart` column of `published` as a list',
          ),
        ],
      );
    },
  );

  test('a column written scoped holds where this SDK scopes the capability '
      'alone', () {
    final report = checkCoverage(
      capabilities: const {
        'geo.a': 'geo',
        'studio.x': 'studio',
        'transport.browser.secret-key': 'transport',
      },
      runners: const [(id: 'geo.a', path: 'a.dart', line: 1)],
      spec: _spec,
      publishedScoped: const {
        'geo.a',
        'studio.x',
        'transport.browser.secret-key',
      },
      api: readDeclaredApi(const []),
    );
    expect(
      [for (final finding in report.findings) '$finding'],
      [
        contains(
          '`geo.a` writes its `dart` column of `published` `scoped`, and SPEC.md section 11 '
          'scopes no such capability',
        ),
      ],
    );
  });

  test('refuses every name of the Dart column where no baseline is read', () {
    final report = checkCoverage(
      capabilities: const {'transport.b': 'transport'},
      runners: const [(id: 'transport.b', path: 'b.dart', line: 1)],
      spec: _spec,
      published: const {
        'transport.b': ['ApiException'],
      },
    );
    expect(
      [for (final finding in report.findings) '$finding'],
      [contains('`transport.b` publishes `ApiException` in its `dart` column')],
    );
  });
}
