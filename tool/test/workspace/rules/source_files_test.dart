import 'package:mountaya_tool/src/workspace/rules/source_files.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  group('isPrinted', () {
    test(
      'holds the printer\'s and Pigeon\'s output and the README snippets',
      () {
        expect(
          isPrinted(
            'packages/mountaya_client/lib/src/generated/rest/itinerary.dart',
          ),
          isTrue,
        );
        expect(
          isPrinted(
            'packages/mountaya_navigation_flutter/lib/src/messages.g.dart',
          ),
          isTrue,
        );
        expect(
          isPrinted('packages/x/ios/x/Sources/x/Messages.g.swift'),
          isTrue,
        );
        expect(
          isPrinted('packages/x/android/src/main/kotlin/Messages.g.kt'),
          isTrue,
        );
        expect(isPrinted('tool/test/printer/goldens/model.dart'), isTrue);
        expect(isPrinted('consumer/pure/lib/readme_snippets.dart'), isTrue);
      },
    );

    test('reads a printed header where the root is given', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_client': purePubspec('mountaya_client')},
        {
          'packages/mountaya_client/lib/rest_schema.dart':
              '// GENERATED FILE. DO NOT EDIT.\nlibrary;',
          'packages/mountaya_client/lib/mountaya_client.dart': 'library;',
        },
      );
      const printed = 'packages/mountaya_client/lib/rest_schema.dart';
      expect(isPrinted(printed), isFalse);
      expect(isPrinted(printed, root: workspace.root), isTrue);
      expect(
        isPrinted(
          'packages/mountaya_client/lib/mountaya_client.dart',
          root: workspace.root,
        ),
        isFalse,
      );
    });

    test('leaves every hand-written file to the laws', () {
      expect(
        isPrinted('packages/mountaya_geo/lib/src/camera/rules/fit.dart'),
        isFalse,
      );
      expect(isPrinted('tool/lib/src/printer/client/shape.dart'), isFalse);
      expect(
        isPrinted('packages/mountaya_geo/lib/src/generated_names/rules/a.dart'),
        isFalse,
      );
    });
  });

  test('every hand-written file: sources, tests, pigeon declarations, tool entry points, and the consumers\' and the examples\'', () {
    final workspace = fakeWorkspace(
      {
        'packages/mountaya_geo': purePubspec('mountaya_geo'),
        'tool':
            'name: mountaya_tool\npublish_to: none\nresolution: workspace\n',
      },
      {
        'packages/mountaya_geo/lib/mountaya_geo.dart': '',
        'packages/mountaya_geo/lib/src/generated/tokens.dart': '',
        'packages/mountaya_geo/test/camera/rules/fit_test.dart': '',
        'packages/mountaya_geo/.dart_tool/package_config.dart': '',
        'packages/mountaya_geo/pigeon/messages.dart': '',
        'tool/lint_naming.dart': '',
        'consumer/pure/pubspec.yaml': 'name: pure',
        'consumer/pure/bin/pure.dart': '',
        'examples/LICENSE': 'MIT License',
        'examples/trail/pubspec.yaml': 'name: mountaya_trail',
        'examples/trail/lib/main.dart': '',
        'examples/trail/integration_test/trail_test.dart': '',
        'examples/trail/build/app.dart': '',
        'examples/trail_session/pubspec.yaml': 'name: mountaya_trail_session',
        'examples/trail_session/bin/trail_session.dart': '',
        'examples/notes/README.md': '',
      },
    );
    expect(
      [
        for (final directory in consumerDirectories(workspace))
          workspace.relative(directory),
      ],
      ['consumer/pure', 'examples/trail', 'examples/trail_session'],
    );
    expect(
      [
        for (final file in handWrittenDartFiles(workspace))
          workspace.relative(file),
      ],
      [
        'consumer/pure/bin/pure.dart',
        'examples/trail/integration_test/trail_test.dart',
        'examples/trail/lib/main.dart',
        'examples/trail_session/bin/trail_session.dart',
        'packages/mountaya_geo/lib/mountaya_geo.dart',
        'packages/mountaya_geo/pigeon/messages.dart',
        'packages/mountaya_geo/test/camera/rules/fit_test.dart',
        'tool/lint_naming.dart',
      ],
    );
  });
}
