import 'package:mountaya_tool/src/workspace/rules/printed_snapshot.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  test('reads what Pigeon printed under a plugin, and nothing else', () {
    final workspace = fakeWorkspace(
      {
        'packages/mountaya_navigation_flutter': flutterPubspec(
          'mountaya_navigation_flutter',
        ),
      },
      {
        'packages/mountaya_navigation_flutter/lib/src/seams/pigeon/messages.g.dart':
            'dart',
        'packages/mountaya_navigation_flutter/ios/x/Sources/x/Messages.g.swift':
            'swift',
        'packages/mountaya_navigation_flutter/android/src/main/kotlin/Messages.g.kt':
            'kotlin',
        'packages/mountaya_navigation_flutter/android/src/main/kotlin/Plugin.kt':
            'hand',
        'packages/mountaya_navigation_flutter/build/x/Messages.g.kt': 'built',
      },
    );
    final outputs = pigeonOutputs(
      p.join(workspace.root, 'packages', 'mountaya_navigation_flutter'),
    );
    expect(outputs, {
      'android/src/main/kotlin/Messages.g.kt': 'kotlin',
      'ios/x/Sources/x/Messages.g.swift': 'swift',
      'lib/src/seams/pigeon/messages.g.dart': 'dart',
    });
  });

  test('names each printed file that moved', () {
    expect(
      printedDifferences({'a': '1', 'b': '2'}, {'a': '1', 'b': '3', 'c': '4'}),
      ['b: differs from what its declaration prints', 'c: printed anew'],
    );
    expect(printedDifferences({'a': '1'}, {}), ['a: no longer printed']);
  });
}
