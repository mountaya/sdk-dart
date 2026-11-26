import 'package:mountaya_tool/src/gates/rules/changelog.dart';
import 'package:test/test.dart';

const _preamble = '''# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The packages' version
and the contract version are two numbers, and the five packages are one release.
''';

List<String> _findings(String? text) => [
  for (final finding in checkChangelog(text).findings) '$finding',
];

void main() {
  test('a changelog in Keep a Changelog\'s form passes', () {
    expect(
      _findings(
        '$_preamble\n## [Unreleased]\n\n### Added\n\n- A thing.\n\n### Performance\n\n- A thing faster.\n\n## [0.2.0] - 2027-01-02\n\n## [0.1.0] - 2026-12-01\n',
      ),
      isEmpty,
    );
  });

  test('refuses a missing, misplaced or repeated Unreleased section', () {
    expect(_findings('$_preamble\n## [0.1.0] - 2026-12-01\n'), [
      contains('no `## [Unreleased]` section'),
    ]);
    expect(
      _findings('$_preamble\n## [0.1.0] - 2026-12-01\n\n## [Unreleased]\n'),
      [contains('`## [Unreleased]` is the first section')],
    );
    expect(
      _findings('$_preamble\n## [Unreleased]\n\n## [Unreleased]\n'),
      contains(contains('appears 2 times')),
    );
    expect(_findings(null), [contains('the changelog is missing')]);
  });

  test('refuses a malformed heading, an unknown kind and versions out of order', () {
    final findings = _findings(
      '$_preamble\n## [Unreleased]\n\n### Improved\n\n## [0.1.0] - 2026-12-01\n\n## [0.2.0] - 2027-01-02\n\n## 0.0.1\n',
    );
    expect(findings, contains(contains('`### Improved` is no kind')));
    expect(
      findings,
      contains(contains('0.2.0 is listed below a version that is not newer')),
    );
    expect(findings, contains(contains('not `## 0.0.1`')));
  });

  test(
    'refuses a preamble that names neither the form nor the two numbers',
    () {
      expect(_findings('# Changelog\n\n## [Unreleased]\n'), hasLength(3));
    },
  );
}
