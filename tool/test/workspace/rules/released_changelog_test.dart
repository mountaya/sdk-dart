import 'package:mountaya_tool/src/workspace/rules/released_changelog.dart';
import 'package:test/test.dart';

void main() {
  test('moves the notes under Unreleased to the version and its date', () {
    expect(
      releasedChangelog(
        '# Changelog\n\n## [Unreleased]\n\n- A thing.\n\n## [0.1.0] - 2026-12-01\n\n- Old.\n',
        '0.2.0',
        '2027-01-02',
      ),
      '# Changelog\n\n## [Unreleased]\n\n## [0.2.0] - 2027-01-02\n\n- A thing.\n\n## [0.1.0] - 2026-12-01\n\n- Old.\n',
    );
    expect(
      releasedChangelog(
        '# Changelog\n\n## [Unreleased]\n\nFirst.\n',
        '0.1.0',
        '2026-12-01',
      ),
      '# Changelog\n\n## [Unreleased]\n\n## [0.1.0] - 2026-12-01\n\nFirst.\n',
    );
  });

  test('leaves a changelog that already holds the version as it is', () {
    const changelog =
        '# Changelog\n\n## [Unreleased]\n\n## [0.1.0] - 2026-12-01\n';
    expect(releasedChangelog(changelog, '0.1.0', '2027-01-02'), changelog);
  });
}
