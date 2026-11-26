import 'package:mountaya_tool/src/gates/rules/doc_snippets.dart';
import 'package:mountaya_tool/src/gates/rules/readme_snippets.dart';
import 'package:mountaya_tool/src/gates/rules/skill_snippets.dart';
import 'package:test/test.dart';

const _page = '''
---
title: "Show a map"
---

# Show a map

{% code-group %}
{% code-block label="Dart" language="dart" %}
```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya(credential: .publishable(key: 'pk_your_publishable_key'));
await client.close();
```
{% /code-block %}
{% code-block label="Swift" language="swift" %}
```swift
let client = Mountaya(credential: .publishable(key: "pk_your_publishable_key"))
```
{% /code-block %}
{% /code-group %}

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

class TrailMap extends StatelessWidget {
  const TrailMap({super.key, required this.map});

  final MapEngine map;

  @override
  Widget build(BuildContext context) => MapView(engine: map);
}
```

{% code-block label="Dart" language="dart" %}
<!-- dart:skip a member of the class above -->
```dart
  @override
  void dispose() {}
```
{% /code-block %}

```dart
import 'package:fake_async/fake_async.dart';
import 'package:test/test.dart';

void main() {
  test('waits', () => fakeAsync((async) => async.elapse(Duration.zero)));
}
```
''';

Fence _fence(List<String> code) => Fence('page.md', 3, code);

void main() {
  group('a page\'s fences', () {
    test('are found inside Markdoc tags and out of them, a skip marker read '
        'directly above its fence inside a code block', () {
      final (:fences, :findings) = documentFences({'map.md': _page});
      expect(findings, isEmpty);
      expect([for (final fence in fences) fence.line], [9, 23, 39, 45]);
      expect(
        [for (final fence in fences) fence.skipped],
        [null, null, 'a member of the class above', null],
      );
    });

    test('a marker above a Markdoc tag, rather than above its fence, is '
        'refused', () {
      final (:fences, :findings) = documentFences({
        'map.md':
            '<!-- dart:skip not here -->\n'
            '{% code-block label="Dart" language="dart" %}\n'
            '```dart\nfinal a = 1;\n```\n'
            '{% /code-block %}\n',
      });
      expect(fences, isEmpty);
      expect(
        [for (final finding in findings) '$finding'],
        [contains('map.md:1: a skip marker stands above no fence')],
      );
    });

    test('are printed as statements, as a library of their own or as a test, '
        'by what each declares and imports', () {
      final (:fences, findings: _) = documentFences({'map.md': _page});
      expect(
        [for (final fence in fences) isLibraryFence(fence)],
        [false, true, false, true],
      );
      expect(
        [for (final fence in fences) isTestFence(fence)],
        [false, false, false, true],
      );
      expect(fenceFilePath(fences[1], 1), 'lib/doc_snippet_1.dart');
      expect(fenceFilePath(fences[3], 2), 'test/doc_snippet_2_test.dart');
      expect(statementsPath(tests: false), 'lib/doc_snippets.dart');
      expect(statementsPath(tests: true), 'test/doc_snippets_test.dart');
    });
  });

  test('a library is told apart by a top-level declaration alone', () {
    for (final line in [
      'class Trail {}',
      'final class Trail {}',
      'abstract interface class Trail {}',
      'sealed class Trail {}',
      'mixin Walking {}',
      'mixin class Walking {}',
      'enum Pace { slow }',
      'extension on int {}',
      'extension type Meters(double value) {}',
      'typedef Line = List<List<double>>;',
      'void main() {}',
      'Future<void> main() async {}',
    ]) {
      expect(isLibraryFence(_fence([line])), isTrue, reason: line);
    }
    for (final line in [
      '  class Indented {}',
      'void mainly() {}',
      '// class in a comment',
    ]) {
      expect(
        isLibraryFence(_fence([line, 'print(1);'])),
        isFalse,
        reason: line,
      );
    }
  });

  test('a fence of declarations alone is a library, and one that opens a '
      'statement or awaits is a function\'s statements', () {
    const declarations = [
      "import 'dart:io';",
      '',
      "final secret = Platform.environment['SECRET'] ?? '';",
      '',
      '// Called with each delivery.',
      'int receive(List<int> body) {',
      '  print(body.length);',
      '  return 200;',
      '}',
      'String? picked;',
      'const zoomIn = Row(',
      '  children: [Text(\'Zoom in\')],',
      ');',
    ];
    expect(isLibraryFence(_fence(declarations)), isTrue);
    for (final statement in [
      'print(secret);',
      'await client.close();',
      'final read = await client.studio.activities.getActivities();',
      'map.setMaxBounds(null);',
      'navigation.state.status;',
      'picked = \'hut\';',
      'count += 1;',
      'count++;',
      'builder..add(1);',
      'values[0] = 1;',
      'if (picked == null) return;',
      'for (final line in lines) {}',
      'try {',
      'switch (event) {',
      'throw StateError(\'no\');',
    ]) {
      expect(
        isLibraryFence(_fence([...declarations, statement])),
        isFalse,
        reason: statement,
      );
    }
    expect(
      isLibraryFence(_fence(["import 'dart:io';", '// Nothing else.'])),
      isFalse,
      reason: 'a fence with no code is no library',
    );
  });

  test('a library fence is printed as written, under a header of fixed '
      'length', () {
    final fence = _fence(['void main() {}']);
    final printed = printFenceFile(fence);
    expect(printed.split('\n'), [
      ...fenceFileHeader(fence),
      'void main() {}',
      '',
    ]);
    expect(printed, startsWith('// Printed from page.md, line 3, by'));
  });

  test('statement fences are printed as the README\'s are, each in a '
      'function of its own', () {
    final printed = printDocSnippets([
      _fence(["import 'dart:io';", '', 'print(pid);']),
    ]);
    expect(printed, contains('abstract final class DocSnippets {'));
    expect(printed, contains('  /// page.md, line 3.'));
    expect(printed, contains("import 'dart:io';"));
    expect(printed, contains('    print(pid);'));
  });

  test('the analyzer\'s lines are split by the file each names, whatever '
      'directory stands above it', () {
    final output = [
      'Analyzing lib, test...',
      'ERROR|COMPILE_TIME_ERROR|UNDEFINED_IDENTIFIER|/a/b/build/doc_snippets/pure/lib/'
          'doc_snippet_1.dart|5|1|1|Undefined name \'x\'.',
      'INFO|LINT|UNNECESSARY_NEW|/private/a/b/build/doc_snippets/pure/lib/'
          'doc_snippets.dart|9|1|1|Unnecessary new.',
      'WARNING|STATIC_WARNING|X|/a/b/build/doc_snippets/pure/test/'
          'doc_snippet_2_test.dart|3|1|1|A warning.',
    ].join('\n');
    final byFile = analyzerLinesByFile(output);
    expect(byFile.keys, [
      'lib/doc_snippet_1.dart',
      'lib/doc_snippets.dart',
      'test/doc_snippet_2_test.dart',
    ]);
    expect(byFile['lib/doc_snippet_1.dart'], hasLength(1));
  });

  test('an issue in a library fence is found at the line of the document it '
      'stands on, and one outside its code at the line the fence opens on', () {
    final fence = _fence([
      "import 'package:mountaya_client/mountaya_client.dart';",
      '',
      'void main() => undefined();',
    ]);
    final header = fenceFileHeader(fence).length;
    final findings = fenceFileFindings([
      'ERROR|COMPILE_TIME_ERROR|UNDEFINED_FUNCTION|/x/lib/doc_snippet_1.dart|'
          '${header + 3}|16|9|The function \'undefined\' isn\'t defined.',
      'INFO|HINT|SOMETHING|/x/lib/doc_snippet_1.dart|1|1|1|In the header.',
      'Analyzing lib...',
    ], fence);
    expect(
      [for (final finding in findings) '$finding'],
      [
        'page.md:6: error undefined_function in the snippet opening on line 3: '
            'The function \'undefined\' isn\'t defined.',
        'page.md:3: info something in the snippet opening on line 3: In the header.',
      ],
    );
  });
}
