import 'package:mountaya_tool/src/gates/rules/skill_snippets.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _skill = '''
# Mountaya's Dart SDK

```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(credential: .publishable('pk_live_0a1b'));
```

```bash
flutter pub add mountaya_client
```

<!-- dart:skip a fragment of the class above -->
```dart
  @override
  void dispose() {}
```
''';

const _reference = '''
# The map

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

Widget view(MapEngine map) => MapView(engine: map);
```
''';

void main() {
  group('the skill\'s fences', () {
    test('are read from every document in order, as the README\'s are', () {
      final (:fences, :findings) = documentFences({
        '../ai/skills/mountaya-sdk-dart/SKILL.md': _skill,
        '../ai/skills/mountaya-sdk-dart/references/map.md': _reference,
      });
      expect(findings, isEmpty);
      expect(
        [for (final fence in fences) '${fence.document}:${fence.line}'],
        [
          '../ai/skills/mountaya-sdk-dart/SKILL.md:3',
          '../ai/skills/mountaya-sdk-dart/SKILL.md:14',
          '../ai/skills/mountaya-sdk-dart/references/map.md:3',
        ],
        reason: 'a fence of another language is no snippet',
      );
      expect(fences[0].needsFlutter, isFalse);
      expect(fences[1].skipped, 'a fragment of the class above');
      expect(fences[2].needsFlutter, isTrue);
      expect(fences[0].code, [
        "import 'package:mountaya_client/mountaya_client.dart';",
        '',
        "final client = Mountaya(credential: .publishable('pk_live_0a1b'));",
      ]);
    });

    test('of a document that does not read are a finding at it, and the '
        'others still read', () {
      final (:fences, :findings) = documentFences({
        '../ai/skills/mountaya-sdk-dart/SKILL.md': '```dart\nfinal a = 1;\n',
        '../ai/skills/mountaya-sdk-dart/references/map.md': _reference,
        '../ai/skills/mountaya-sdk-dart/references/client.md':
            '<!-- dart:skip -->\n```dart\nfinal b = 2;\n```\n',
      });
      expect(fences, hasLength(1));
      expect(
        [for (final finding in findings) '$finding'],
        [
          contains(
            'SKILL.md: ../ai/skills/mountaya-sdk-dart/SKILL.md:1: a '
            'fence that is never closed',
          ),
          contains('a skip marker names the reason it skips'),
        ],
      );
    });

    test('are read SKILL.md first, then the rest by path', () {
      expect(
        skillDocumentOrder([
          'references/map.md',
          'SKILL.md',
          'references/client.md',
        ]),
        ['SKILL.md', 'references/client.md', 'references/map.md'],
      );
    });
  });

  test('a missing checkout insists under CI alone', () {
    expect(isContinuousIntegration(const {'CI': 'true'}), isTrue);
    expect(isContinuousIntegration(const {'CI': '1'}), isTrue);
    expect(isContinuousIntegration(const {}), isFalse);
    expect(isContinuousIntegration(const {'CI': ''}), isFalse);
  });

  test('the checkout is ai beside the repository, or MOUNTAYA_AI_DIR', () {
    final root = p.join(p.separator, 'work', 'sdk-dart');
    expect(aiCheckout(root, const {}), p.join(p.separator, 'work', 'ai'));
    expect(
      aiCheckout(root, const {'MOUNTAYA_AI_DIR': '/drafts/ai'}),
      p.normalize('/drafts/ai'),
    );
    expect(
      aiCheckout(root, const {'MOUNTAYA_AI_DIR': '  '}),
      p.join(p.separator, 'work', 'ai'),
    );
  });

  test('a consumer of the skill is its committed twin, renamed, the packages '
      'reached by their absolute path', () {
    const committed = '''
name: mountaya_consumer_pure
publish_to: none

dependencies:
  mountaya_client:
    path: ../../packages/mountaya_client
dependency_overrides:
  mountaya_client:
    path: ../../packages/mountaya_client
''';
    expect(
      snippetConsumerPubspec(
        committed,
        name: 'mountaya_skill_snippets_pure',
        packages: '/work/sdk-dart/packages',
      ),
      '''
name: mountaya_skill_snippets_pure
publish_to: none

dependencies:
  mountaya_client:
    path: /work/sdk-dart/packages/mountaya_client
dependency_overrides:
  mountaya_client:
    path: /work/sdk-dart/packages/mountaya_client
''',
    );
  });

  test('an issue the analyzer finds is told at the fence it is in, and one '
      'outside every snippet at the printed library', () {
    final (:fences, findings: _) = documentFences({
      '../ai/skills/mountaya-sdk-dart/SKILL.md': _skill,
      '../ai/skills/mountaya-sdk-dart/references/map.md': _reference,
    });
    final printed = printSkillSnippets(fences);
    expect(printed, contains('abstract final class SkillSnippets {'));
    expect(
      printed,
      contains(
        '// Skipped, ../ai/skills/mountaya-sdk-dart/SKILL.md:14: a fragment '
        'of the class above.',
      ),
    );
    final lines = printed.split('\n');
    final inFirst = lines.indexWhere((line) => line.contains('Mountaya(')) + 1;
    final inSecond = lines.indexWhere((line) => line.contains('MapView(')) + 1;
    final output = [
      'ERROR|COMPILE_TIME_ERROR|UNDEFINED_METHOD|/x/lib/skill_snippets.dart|'
          '$inFirst|20|8|The method \'Mountaya\' isn\'t defined.',
      'INFO|LINT|UNNECESSARY_TYPE_NAME|/x/lib/skill_snippets.dart|$inSecond|'
          '5|3|A message | with a bar.',
      'ERROR|COMPILE_TIME_ERROR|URI_DOES_NOT_EXIST|/x/lib/skill_snippets.dart|'
          '9|8|40|Target of URI doesn\'t exist.',
      'Analyzing lib...',
    ].join('\n');
    expect(
      [
        for (final finding in analyzerFindings(
          output,
          printed,
          'build/skill_snippets/pure/lib/skill_snippets.dart',
        ))
          '$finding',
      ],
      [
        '../ai/skills/mountaya-sdk-dart/SKILL.md:3: error undefined_method in '
            'the snippet opening here: The method \'Mountaya\' isn\'t defined.',
        '../ai/skills/mountaya-sdk-dart/references/map.md:3: info '
            'unnecessary_type_name in the snippet opening here: A message | '
            'with a bar.',
        'build/skill_snippets/pure/lib/skill_snippets.dart:9: error '
            'uri_does_not_exist: Target of URI doesn\'t exist.',
      ],
    );
  });

  test('an analyzer line is read into its issue, a bar in its message kept, '
      'and a progress line into none', () {
    expect(
      analyzerIssue(
        'INFO|LINT|UNNECESSARY_TYPE_NAME|/x/lib/a.dart|12|5|3|A message | with a bar.',
      ),
      (
        severity: 'info',
        code: 'unnecessary_type_name',
        file: '/x/lib/a.dart',
        line: 12,
        message: 'A message | with a bar.',
      ),
    );
    expect(analyzerIssue('Analyzing lib...'), isNull);
    expect(analyzerIssue('ERROR|A|B|/x/lib/a.dart|x|1|1|No line.'), isNull);
  });

  test('the skill\'s copy of a consumer\'s analysis options leaves the const '
      'lints out, and every other line as written', () {
    const options = '''
linter:
  rules:
    - avoid_dynamic_calls
    - prefer_const_constructors
    - prefer_const_literals_to_create_immutables
    - unawaited_futures
''';
    expect(withoutConstLints(options), '''
linter:
  rules:
    - avoid_dynamic_calls
    - unawaited_futures
''');
  });

  group('the floors the skill states', () {
    const entry = '../ai/skills/mountaya-sdk-dart/SKILL.md';
    const floors = {
      'Dart': {
        '3.10': ['packages/mountaya_client/pubspec.yaml'],
        '3.12': ['packages/mountaya_elements_flutter/pubspec.yaml'],
      },
      'Flutter': {
        '3.44': ['packages/mountaya_elements_flutter/pubspec.yaml'],
      },
      'iOS': {
        '14.0': ['packages/mountaya_navigation_flutter/ios/x/Package.swift'],
        '15.5': ['packages/mountaya_elements_flutter/ios/x/Package.swift'],
      },
      'Android': {
        'API level 24': [
          'packages/mountaya_elements_flutter/android/build.gradle.kts',
        ],
      },
    };
    const stated = '''
The pure packages take Dart 3.10 or newer, and the plugins Dart 3.12
or newer and Flutter 3.44 or newer: the navigation plugin iOS 14 or newer,
the elements iOS 15.5 or newer, and both Android API level 24 or newer.
''';

    test('pass where each is a floor a package states, and each is stated', () {
      expect(
        skillFloorFindings({entry: stated}, floors, entry: entry),
        isEmpty,
      );
    });

    test('find a floor stated that no package states, where it stands', () {
      final findings = skillFloorFindings(
        {entry: '$stated\nA map needs iOS 16 or newer, and minSdk = 26.\n'},
        floors,
        entry: entry,
      );
      expect(
        [for (final finding in findings) '$finding'],
        [
          '$entry:5: `iOS 16 or newer` states 16 as the iOS floor, and the packages\' files state '
              '14.0 and 15.5',
          '$entry:5: `minSdk = 26` states API level 26 as the Android floor, and the packages\' '
              'files state API level 24',
        ],
      );
    });

    test('find each floor a package states that the skill states nowhere', () {
      final findings = skillFloorFindings(
        {entry: 'Dart 3.10 or newer, Flutter 3.44 or newer.'},
        floors,
        entry: entry,
      );
      expect(
        [for (final finding in findings) finding.message],
        [
          contains('the skill states nowhere the Dart floor 3.12'),
          contains('the skill states nowhere the iOS floor 14.0'),
          contains('the skill states nowhere the iOS floor 15.5'),
          contains('`API level 24 or newer`'),
        ],
      );
    });
  });
}
