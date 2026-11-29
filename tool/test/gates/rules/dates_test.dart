import 'package:mountaya_tool/src/gates/rules/dates.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

const _geo = 'packages/mountaya_geo';
const _elements = 'packages/mountaya_elements_flutter';
const _home = '$_geo/lib/src/format/rules/locale_date_text.dart';

/// A home that writes a date as the real one does, through `package:intl`.
const _homeSource = '''
import 'package:intl/intl.dart';
String written(DateTime at) => DateFormat('d MMM y', 'fr').format(at);
''';

Workspace _workspace(Map<String, String> files) => fakeWorkspace(
  {
    _geo: purePubspec('mountaya_geo'),
    _elements: flutterPubspec('mountaya_elements_flutter'),
  },
  {_home: _homeSource, ...files},
);

List<String> _findings(Workspace workspace, {Map<String, String>? homes}) => [
  for (final finding in dateFindings(workspace, homes: homes ?? dateHomes))
    finding.toString(),
];

void main() {
  test('refuses a date written anywhere a reader reads but the home', () {
    final findings = _findings(
      _workspace({
        '$_elements/lib/src/renderer/widgets/card.dart': '''
import 'package:intl/intl.dart';
String card(DateTime at) => DateFormat.yMMMd('fr').format(at);
''',
        '$_geo/lib/src/format/rules/other.dart': '''
import 'package:intl/intl.dart' show DateFormat;
DateFormat? held;
''',
        '$_elements/lib/src/renderer/widgets/clock.dart': '''
String clock(Object localizations, Object time) =>
    (localizations as dynamic).formatTimeOfDay(time) as String;
String day(Object localizations, DateTime at) =>
    (localizations as dynamic).formatMediumDate(at) as String;
''',
        'examples/trail/pubspec.yaml': 'name: trail\n',
        'examples/trail/lib/progress.dart': '''
import 'package:intl/intl.dart';
String progress(DateTime at) => DateFormat.Hm('fr').format(at);
''',
        'examples/trail_session/pubspec.yaml': 'name: trail_session\n',
        'examples/trail_session/bin/serve.dart': '''
import 'package:intl/intl.dart';
void main() => DateFormat('y').format(DateTime.utc(2027));
''',
      }),
    );

    expect(
      findings,
      contains(
        contains(
          'renderer/widgets/card.dart:2: names `DateFormat`, `package:intl`\'s formatter',
        ),
      ),
    );
    expect(
      findings,
      contains(contains('format/rules/other.dart:1: names `DateFormat`')),
    );
    expect(
      findings,
      contains(contains('format/rules/other.dart:2: names `DateFormat`')),
    );
    expect(
      findings,
      contains(contains('widgets/clock.dart:2: calls `formatTimeOfDay`')),
    );
    expect(
      findings,
      contains(contains('widgets/clock.dart:4: calls `formatMediumDate`')),
    );
    expect(
      findings,
      contains(
        contains('examples/trail/lib/progress.dart:2: names `DateFormat`'),
      ),
    );
    expect(
      findings,
      contains(
        contains('examples/trail_session/bin/serve.dart:2: names `DateFormat`'),
      ),
    );
    // A line is named once, however many times it names a writer.
    expect(
      findings.where((finding) => finding.contains('card.dart:2:')),
      hasLength(1),
    );
    expect(findings, isNot(contains(contains(_home))));
  });

  test(
    'leaves the home, a test, a printed file and a machine format alone',
    () {
      final findings = _findings(
        _workspace({
          '$_geo/test/format/rules/written_test.dart': '''
import 'package:intl/intl.dart';
final expected = DateFormat('d MMM y', 'fr');
''',
          '$_geo/lib/src/generated/printed.dart': '''
// GENERATED FILE. DO NOT EDIT.
import 'package:intl/intl.dart';
final printed = DateFormat('y');
''',
          '$_geo/lib/src/format/rules/stamp.dart':
              'String stamp(DateTime at) => at.toIso8601String();\n',
          'examples/trail/pubspec.yaml': 'name: trail\n',
          'examples/trail/test/progress_test.dart': '''
import 'package:intl/intl.dart';
final expected = DateFormat.Hm('fr');
''',
        }),
      );

      expect(findings, isEmpty);
    },
  );

  test('refuses a home that writes no date', () {
    final findings = _findings(
      _workspace({}),
      homes: const {
        '$_geo/lib/src/format/rules/moved.dart': 'A home that moved away.',
      },
    );

    expect(
      findings,
      contains(
        contains(
          'moved.dart: is named the home of every date, and writes none',
        ),
      ),
    );
    // The file that does write one is then held as any other.
    expect(
      findings,
      contains(contains('locale_date_text.dart:2: names `DateFormat`')),
    );
  });
}
