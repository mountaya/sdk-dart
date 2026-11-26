import 'dart:io';

import 'package:mountaya_tool/src/gates/contracts/gate_report.dart';
import 'package:mountaya_tool/src/gates/rules/dart_source.dart';
import 'package:mountaya_tool/src/gates/rules/hot_path_budgets.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

/// The budget tests a planted file holds, read as the gate reads them.
List<BudgetTest> _planted(String text, [String path = 'planted_test.dart']) =>
    budgetTestsIn(DartSource.parse('/$path', text), path);

/// A list of hot paths as the contract writes one, each `(id, sdks)`.
String _list(List<(String, List<String>)> paths) => [
  'paths:',
  for (final (id, sdks) in paths) ...[
    '  - id: $id',
    '    sdks: [${sdks.join(', ')}]',
    '    holds: >-',
    '      A sentence saying what the budget of $id holds.',
  ],
].join('\n');

/// What [report] found, each as the gate prints it.
List<String> _found(GateReport report) => [
  for (final finding in report.findings) finding.toString(),
];

void main() {
  test(
    'names a budget\'s constant after its hot path, as Effective Dart names a '
    'constant',
    () {
      expect(budgetConstantOf('profile-cursor'), 'profileCursorBudget');
      expect(budgetConstantOf('hover-hit-test'), 'hoverHitTestBudget');
      expect(budgetConstantOf('pin-images'), 'pinImagesBudget');
      expect(budgetConstantOf('minute'), 'minuteBudget');
    },
  );

  group('the contract\'s list', () {
    test('reads each hot path with the SDKs that budget it', () {
      final listed = readHotPaths(
        _list([
          ('route-measure', ['typescript', 'dart', 'swift', 'kotlin']),
          ('dirty-tick', ['typescript']),
        ]),
      );
      expect(
        [for (final path in listed) path.id],
        ['route-measure', 'dirty-tick'],
      );
      expect(listed.first.sdks, contains(hotPathSdk));
      expect(listed.last.sdks, isNot(contains(hotPathSdk)));
      expect(listed.first.holds, startsWith('A sentence saying'));
    });

    test('refuses a list of any other shape, which would hold this SDK to '
        'nothing', () {
      Matcher refused(String reason) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(reason),
        ),
      );
      expect(
        () => readHotPaths('paths: [oops'),
        refused('does not read as YAML'),
      );
      expect(
        () => readHotPaths('entries: []'),
        refused('holds no `paths:` list'),
      );
      expect(
        () => readHotPaths('paths:\n  - id: route-measure\n'),
        refused('entry 1 is no mapping'),
      );
      expect(
        () => readHotPaths(
          _list([
            ('Route_Measure', ['dart']),
          ]),
        ),
        refused('is no kebab-case id'),
      );
      expect(
        () => readHotPaths(
          _list([
            ('route-measure', ['dart']),
            ('route-measure', ['swift']),
          ]),
        ),
        refused('is listed twice'),
      );
      expect(
        () => readHotPaths(
          _list([
            ('route-measure', ['dart', 'go']),
          ]),
        ),
        refused('names `go` among its sdks'),
      );
    });
  });

  group('the scanner', () {
    test('finds a planted budget test asserting against its constant', () {
      // The positive control: every rule of the gate filters what the scanner returns, and a
      // scanner that returned nothing would agree with any list at all.
      const planted = '''
const int routeMeasureBudget = 1;

void main() {
  test('hot-path budget route-measure: a planted burst', () {
    expect(measured, hasLength(routeMeasureBudget));
  });
}
''';
      expect(_planted(planted), [
        (
          id: 'route-measure',
          path: 'planted_test.dart',
          line: 4,
          title: 'hot-path budget route-measure: a planted burst',
          asserted: true,
          declared: true,
          switchedOff: false,
        ),
      ]);
    });

    test('reads a title split across strings, or interpolated past its '
        'hot path, and a constant passed at any depth of the matcher', () {
      const planted = r'''
const int pinImagesBudget = 1;

void main() {
  for (final card in [true, false]) {
    testWidgets('hot-path budget pin-images: forty markers '
        'of four looks', (tester) async {
      expect(drawn.values, everyElement(lessThanOrEqualTo(pinImagesBudget)));
    });
    testWidgets('hot-path budget pin-images: ${card ? 'a' : 'b'}', (t) async {
      expect(drawn, {for (final look in looks) look: pinImagesBudget});
    });
    testWidgets('hot-path budget pin-' 'images: split before its colon', (t) async {
      await expectLater(drawn, completion(2 * pinImagesBudget));
    });
  }
}
''';
      final found = _planted(planted);
      expect(
        [for (final test in found) test.title],
        [
          'hot-path budget pin-images: forty markers of four looks',
          "hot-path budget pin-images: \${card ? 'a' : 'b'}",
          'hot-path budget pin-images: split before its colon',
        ],
      );
      expect(found.every(holdsBudget), isTrue);
    });

    test('reports a planted budget test that asserts nothing, asserts another '
        'constant, or stands beside no constant', () {
      const planted = '''
const int hoverHitTestBudget = 1;
final int channelQueriesBudget = 1;

void main() {
  test('hot-path budget hover-hit-test: counts and asserts nothing', () {
    final hits = hoverHitTestBudget;
  });
  test('hot-path budget hover-hit-test: names it only as the actual', () {
    expect(hoverHitTestBudget, isPositive);
  });
  test('hot-path budget hover-hit-test: asserts another\\'s constant', () {
    expect(hits, lessThanOrEqualTo(sourcePushesBudget));
  });
  test('hot-path budget source-pushes: declares none', () {
    expect(pushes, lessThanOrEqualTo(sourcePushesBudget));
  });
  test('hot-path budget channel-queries: declares it final', () {
    expect(queries, lessThanOrEqualTo(channelQueriesBudget));
  });
  test('hot-path budget route-measure: hands its body by name', _body);
}
''';
      expect(
        [
          for (final test in _planted(planted))
            (test.id, test.asserted, test.declared),
        ],
        [
          ('hover-hit-test', false, true),
          ('hover-hit-test', false, true),
          ('hover-hit-test', false, true),
          ('source-pushes', true, false),
          ('channel-queries', true, false),
          ('route-measure', false, false),
        ],
      );
    });

    test('reads a budget test as switched off by its own skip, a group\'s at '
        'any depth, or the library\'s', () {
      const planted = '''
const int zoomThresholdBudget = 1;

void main() {
  test('hot-path budget zoom-threshold: skipped with a reason',
      skip: 'flaky', () {
    expect(redraws, lessThanOrEqualTo(zoomThresholdBudget));
  });
  testWidgets('hot-path budget zoom-threshold: skipped', skip: true, (t) async {
    expect(redraws, lessThanOrEqualTo(zoomThresholdBudget));
  });
  group('budgets', skip: true, () {
    group('nested', () {
      test('hot-path budget zoom-threshold: two groups under a skip', () {
        expect(redraws, lessThanOrEqualTo(zoomThresholdBudget));
      });
    });
  });
  group('running', skip: false, () {
    test('hot-path budget zoom-threshold: under a group that runs',
        skip: null, () {
      expect(redraws, lessThanOrEqualTo(zoomThresholdBudget));
    });
  });
}
''';
      expect(
        [for (final test in _planted(planted)) test.switchedOff],
        [true, true, true, false],
      );
      final skipped = _planted("@Skip('later')\nlibrary;\n\n$planted");
      expect(skipped.every((test) => test.switchedOff), isTrue);
    });

    test('names nothing where a title stands in a comment, in another call or '
        'opens otherwise', () {
      const planted = '''
const int scrubRootBudget = 0;

void main() {
  // test('hot-path budget scrub-root: a title in a comment', () {});
  print('hot-path budget scrub-root: a title in a string');
  group('hot-path budget scrub-root: a group is no test', () {});
  test('a hot-path budget scrub-root: opens otherwise', () {
    expect(renders, lessThanOrEqualTo(scrubRootBudget));
  });
  test('hot-path budget Scrub_Root: no kebab-case id', () {});
  other.test('hot-path budget scrub-root: called on something', () {});
}
''';
      expect(_planted(planted), isEmpty);
    });
  });

  group('the gate', () {
    const live = '''
const int routeMeasureBudget = 1;

void main() {
  test('hot-path budget route-measure: thirty fixes', () {
    expect(measured, hasLength(routeMeasureBudget));
  });
}
''';

    test('passes where every hot path listed for dart keeps a live budget '
        'test, and reads the consumers\' tests too', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_geo': purePubspec('mountaya_geo')},
        {
          'packages/mountaya_geo/test/navigation/engines/route_following_engine_test.dart':
              live,
          'consumer/pure/pubspec.yaml': 'name: pure\n',
          'consumer/pure/integration_test/pins_test.dart': '''
const int pinImagesBudget = 1;

void main() {
  testWidgets('hot-path budget pin-images: on a device', (tester) async {
    expect(drawn, lessThanOrEqualTo(pinImagesBudget));
  });
}
''',
          // A helper under test/ is no test file, and a budget test written there never runs.
          'packages/mountaya_geo/test/support/fixtures.dart': live,
        },
      );
      final report = checkHotPathBudgets(
        workspace,
        listed: readHotPaths(
          _list([
            ('route-measure', ['typescript', 'dart']),
            ('pin-images', ['dart', 'swift']),
            ('dirty-tick', ['typescript']),
          ]),
        ),
      );
      expect(_found(report), isEmpty);
      expect(report.checked, startsWith('2 hot paths listed for dart checked'));
      expect(report.checked, contains('(2 budget tests in 2 test files)'));
    });

    test('fails on a listed hot path with no live budget test, and on a budget '
        'test naming one the contract does not list for dart', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_geo': purePubspec('mountaya_geo')},
        {
          'packages/mountaya_geo/test/a_test.dart': live,
          'packages/mountaya_geo/test/b_test.dart': '''
const int dirtyTickBudget = 1;
const int mysteryBudget = 1;

void main() {
  test('hot-path budget dirty-tick: another SDK\\'s hot path', () {
    expect(bumps, lessThanOrEqualTo(dirtyTickBudget));
  });
  test('hot-path budget mystery: listed nowhere', () {
    expect(bumps, lessThanOrEqualTo(mysteryBudget));
  });
}
''',
        },
      );
      final report = checkHotPathBudgets(
        workspace,
        listed: readHotPaths(
          _list([
            ('route-measure', ['dart']),
            ('pin-images', ['dart']),
            ('dirty-tick', ['typescript']),
          ]),
        ),
      );
      expect(_found(report), [
        contains(
          '../schemas/sdk/hot-paths.yaml: `pin-images` is listed for dart with no live '
          'budget test',
        ),
        contains(
          'packages/mountaya_geo/test/b_test.dart:5: `hot-path budget dirty-tick: another '
          'SDK\'s hot path` names `dirty-tick`, which the contract does not list for dart',
        ),
        contains(
          'b_test.dart:8: `hot-path budget mystery: listed nowhere` names `mystery`',
        ),
      ]);
    });

    test('fails on a budget test that asserts nothing, stands beside no '
        'constant or is switched off, which holds its hot path no more', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_geo': purePubspec('mountaya_geo')},
        {
          'packages/mountaya_geo/test/a_test.dart': '''
const int routeMeasureBudget = 1;

void main() {
  test('hot-path budget route-measure: asserts nothing', () {
    final measured = routeMeasureBudget;
  });
  test('hot-path budget pin-images: declares nothing', () {
    expect(drawn, lessThanOrEqualTo(pinImagesBudget));
  });
  test('hot-path budget route-measure: off', skip: true, () {
    expect(measured, hasLength(routeMeasureBudget));
  });
}
''',
        },
      );
      final report = checkHotPathBudgets(
        workspace,
        listed: readHotPaths(
          _list([
            ('route-measure', ['dart']),
            ('pin-images', ['dart']),
          ]),
        ),
      );
      expect(_found(report), [
        contains('`pin-images` is listed for dart with no live budget test'),
        contains('`route-measure` is listed for dart with no live budget test'),
        contains(
          'a_test.dart:4: `hot-path budget route-measure: asserts nothing` asserts nothing '
          'against `routeMeasureBudget`',
        ),
        contains(
          'a_test.dart:7: `hot-path budget pin-images: declares nothing` stands in a file that '
          'declares no top-level `const pinImagesBudget`',
        ),
        contains(
          'a_test.dart:10: `hot-path budget route-measure: off` is switched off',
        ),
      ]);
    });

    test('holds each budget test to its constant alone where the contract is '
        'absent, and fails where the run requires it', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_geo': purePubspec('mountaya_geo')},
        {
          'packages/mountaya_geo/test/a_test.dart': '''
const int routeMeasureBudget = 1;

void main() {
  test('hot-path budget route-measure: asserts nothing', () {});
}
''',
        },
      );
      final tolerated = checkHotPathBudgets(workspace, listed: null);
      expect(_found(tolerated), [contains('asserts nothing')]);
      expect(tolerated.notes, [contains('list of hot paths is absent')]);
      final required = checkHotPathBudgets(
        workspace,
        listed: null,
        absent: const Finding('../schemas', 'the schemas checkout is absent'),
      );
      expect(_found(required), [
        '../schemas: the schemas checkout is absent',
        contains('asserts nothing'),
      ]);
    });

    test('reads every test tree it claims to', () {
      // The walk's own control: a tree it resolved to nothing would leave the list judging an
      // empty set, and an empty set holds no budget and breaks no rule.
      final root = locateWorkspaceRoot();
      if (root == null) fail('no workspace above ${Directory.current.path}');
      final files = budgetTestFiles(readWorkspace(root));
      for (final tree in [
        'packages/mountaya_client/test',
        'packages/mountaya_geo/test',
        'packages/mountaya_navigation_flutter/test',
        'packages/mountaya_elements_flutter/test',
        'tool/test',
        'consumer/pure/test',
        'consumer/flutter_app/test',
        'consumer/flutter_app/integration_test',
      ]) {
        expect(
          files.any((file) => p.isWithin(p.join(root, tree), file)),
          isTrue,
          reason: 'no test file found under $tree',
        );
      }
    });
  });
}
