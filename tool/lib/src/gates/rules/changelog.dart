import '../contracts/gate_report.dart';

/// The section headings a version holds: the six Keep a Changelog 1.1.0 knows, and `Performance`,
/// what a release makes faster or smaller with every answer the same, which the native SDKs'
/// changelogs hold under the same heading (SPEC.md section 10).
const Set<String> changeKinds = {
  'Added',
  'Changed',
  'Deprecated',
  'Removed',
  'Fixed',
  'Security',
  'Performance',
};

/// Holds `CHANGELOG.md` to Keep a Changelog (SPEC.md section 10): a `# Changelog` title and a
/// preamble saying the packages' version and the contract's are two numbers and the five
/// packages one release, one `## [Unreleased]` section first, every other section a released
/// version and its date, newest first, and no heading but the kinds of [changeKinds].
GateReport checkChangelog(String? text, {String path = 'CHANGELOG.md'}) {
  final findings = <Finding>[];
  if (text == null) {
    return GateReport(
      gate: 'lint:changelog',
      checked: 'no $path',
      findings: [
        Finding(
          path,
          'the changelog is missing: write one in Keep a Changelog\'s form',
        ),
      ],
    );
  }
  final lines = text.split('\n');
  void find(int index, String message) =>
      findings.add(Finding(path, message, line: index + 1));

  if (lines.isEmpty || lines.first.trim() != '# Changelog') {
    find(0, 'the changelog opens with `# Changelog`');
  }
  final firstSection = lines.indexWhere((line) => line.startsWith('## '));
  final preamble = (firstSection < 0 ? lines : lines.sublist(0, firstSection))
      .join(' ');
  if (!preamble.contains('Keep a Changelog')) {
    find(0, 'the preamble names Keep a Changelog, the form the file follows');
  }
  if (!RegExp('contract', caseSensitive: false).hasMatch(preamble)) {
    find(
      0,
      'the preamble says the packages\' version and the contract\'s are two numbers',
    );
  }
  if (!RegExp(
    r'five packages|one release',
    caseSensitive: false,
  ).hasMatch(preamble)) {
    find(0, 'the preamble says the five packages are one release');
  }

  final versionHeading = RegExp(
    r'^## \[(\d+)\.(\d+)\.(\d+)\] - (\d{4})-(\d{2})-(\d{2})$',
  );
  var unreleased = 0;
  var sections = 0;
  List<int>? previous;
  for (var index = 0; index < lines.length; index += 1) {
    final line = lines[index];
    if (line.startsWith('## ')) {
      sections += 1;
      if (line.trimRight() == '## [Unreleased]') {
        unreleased += 1;
        if (sections != 1) {
          find(
            index,
            '`## [Unreleased]` is the first section, above every release',
          );
        }
        continue;
      }
      final match = versionHeading.firstMatch(line.trimRight());
      if (match == null) {
        find(
          index,
          'a section is `## [Unreleased]` or `## [MAJOR.MINOR.PATCH] - YYYY-MM-DD`, not `$line`',
        );
        continue;
      }
      final version = [
        for (var group = 1; group <= 3; group += 1)
          int.parse(match[group] ?? '0'),
      ];
      final month = int.parse(match[5] ?? '0');
      final day = int.parse(match[6] ?? '0');
      if (month < 1 || month > 12 || day < 1 || day > 31) {
        find(index, 'the date of ${version.join('.')} is no calendar date');
      }
      if (previous != null && _compare(version, previous) >= 0) {
        find(
          index,
          '${version.join('.')} is listed below a version that is not newer: newest first',
        );
      }
      previous = version;
    } else if (line.startsWith('### ')) {
      final kind = line.substring(4).trim();
      if (!changeKinds.contains(kind)) {
        find(
          index,
          '`### $kind` is no kind Keep a Changelog knows: ${changeKinds.join(', ')}',
        );
      }
    } else if (line.startsWith('# ') && index != 0) {
      find(index, 'one `#` title, at the top');
    }
  }
  if (unreleased == 0) {
    findings.add(
      Finding(
        path,
        'no `## [Unreleased]` section: a change a consumer can see adds a line there',
      ),
    );
  } else if (unreleased > 1) {
    findings.add(
      Finding(
        path,
        '`## [Unreleased]` appears $unreleased times: once, at the top',
      ),
    );
  }
  return GateReport(
    gate: 'lint:changelog',
    checked: '$path: $sections sections, ${sections - unreleased} released',
    findings: findings,
  );
}

int _compare(List<int> a, List<int> b) {
  for (var index = 0; index < 3; index += 1) {
    if (a[index] != b[index]) return a[index].compareTo(b[index]);
  }
  return 0;
}
