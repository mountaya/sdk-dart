import 'package:mountaya_tool/src/gates/rules/readme_snippets.dart';
import 'package:test/test.dart';

const _readme = '''
# Title

```dart
import 'package:mountaya_client/mountaya_client.dart';

final client = Mountaya();
```

<!-- dart:skip a widget tree, which needs a BuildContext -->
```dart
Widget build(BuildContext context) => const MapView();
```

```sh
mise run ci
```

```dart
import 'package:flutter/widgets.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

const view = MapView();
```
''';

void main() {
  test('reads each Dart fence, its line, its skip reason and whether it needs Flutter', () {
    final fences = dartFences('README.md', _readme);
    expect([for (final fence in fences) fence.line], [3, 10, 18]);
    expect(
      [for (final fence in fences) fence.skipped],
      [null, 'a widget tree, which needs a BuildContext', null],
    );
    expect(
      [for (final fence in fences) fence.needsFlutter],
      [false, false, true],
    );
  });

  test('refuses an unclosed fence and a marker with no reason or above no Dart fence', () {
    expect(
      () => dartFences('R.md', '```dart\nfinal a = 1;\n'),
      throwsFormatException,
    );
    expect(
      () => dartFences('R.md', '<!-- dart:skip -->\n```dart\n```\n'),
      throwsFormatException,
    );
    expect(
      () => dartFences('R.md', '<!-- dart:skip why -->\n```sh\nls\n```\n'),
      throwsFormatException,
    );
    expect(
      () => dartFences('R.md', '<!-- dart:skip why -->\nprose\n'),
      throwsFormatException,
    );
  });

  test('prints each compiled snippet as a function, imports gathered, skips listed', () {
    final printed = printSnippets(
      dartFences('README.md', _readme).sublist(0, 2),
      rewrite: 'mise run readme',
    );
    expect(printed, contains('// 1 snippets compiled, 1 skipped.'));
    expect(
      printed,
      contains(
        '// Skipped, README.md:10: a widget tree, which needs a BuildContext.',
      ),
    );
    expect(
      printed,
      contains("import 'package:mountaya_client/mountaya_client.dart';"),
    );
    expect(
      printed,
      contains(
        '  static Future<void> snippet1() async {\n    final client = Mountaya();\n  }',
      ),
    );
    expect(printed, isNot(contains('MapView')));
  });
}
