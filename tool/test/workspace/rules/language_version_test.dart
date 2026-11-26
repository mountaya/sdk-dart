import 'dart:io';

import 'package:mountaya_tool/src/workspace/rules/language_version.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  group('languageVersionOfConstraint', () {
    test('is the major and minor of the lowest SDK a constraint admits', () {
      expect(languageVersionOfConstraint('^3.12.0'), '3.12');
      expect(languageVersionOfConstraint('>=3.10.0 <4.0.0'), '3.10');
      expect(languageVersionOfConstraint('>=3.10.0-0 <4.0.0'), '3.10');
      expect(languageVersionOfConstraint('3.14.0'), '3.14');
    });

    test('refuses a constraint that states no lowest version', () {
      expect(
        () => languageVersionOfConstraint('any'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => languageVersionOfConstraint('<4.0.0'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('filesByLanguageVersion', () {
    test('reads each file\'s version from its own package\'s pubspec, a package nothing has '
        'resolved included', () {
      final workspace = fakeWorkspace(
        {
          'packages/mountaya_client': purePubspec('mountaya_client'),
          'packages/mountaya_elements_flutter': flutterPubspec(
            'mountaya_elements_flutter',
          ),
        },
        {
          'packages/mountaya_client/lib/client.dart': '',
          'packages/mountaya_client/test/deep/nested/client_test.dart': '',
          'packages/mountaya_elements_flutter/lib/elements.dart': '',
          // An example outside the workspace, its own pubspec and no package configuration:
          // only its builds resolve it.
          'examples/trail/pubspec.yaml': [
            'name: trail',
            'publish_to: none',
            'environment:',
            '  sdk: ^3.12.0',
          ].join('\n'),
          'examples/trail/lib/trail_screen.dart': '',
        },
      );
      String file(String path) => p.join(workspace.root, path);
      expect(
        Directory(file('examples/trail/.dart_tool')).existsSync(),
        isFalse,
      );

      final groups = filesByLanguageVersion([
        file('examples/trail/lib/trail_screen.dart'),
        file('packages/mountaya_client/lib/client.dart'),
        file('packages/mountaya_client/test/deep/nested/client_test.dart'),
        file('packages/mountaya_elements_flutter/lib/elements.dart'),
      ], root: workspace.root);

      expect(groups, {
        '3.12': [
          file('examples/trail/lib/trail_screen.dart'),
          file('packages/mountaya_elements_flutter/lib/elements.dart'),
        ],
        '3.10': [
          file('packages/mountaya_client/lib/client.dart'),
          file('packages/mountaya_client/test/deep/nested/client_test.dart'),
        ],
      });
    });

    test('refuses a package whose pubspec states no SDK', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_client': purePubspec('mountaya_client')},
        {
          'examples/bare/pubspec.yaml': 'name: bare\npublish_to: none\n',
          'examples/bare/lib/bare.dart': '',
        },
      );
      expect(
        () => filesByLanguageVersion([
          p.join(workspace.root, 'examples/bare/lib/bare.dart'),
        ], root: workspace.root),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('packageDirectoryOf', () {
    test('is the nearest directory holding a pubspec, or the root', () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_client': purePubspec('mountaya_client')},
        {'packages/mountaya_client/test/a/b/c_test.dart': '', 'notes.dart': ''},
      );
      expect(
        packageDirectoryOf(
          p.join(
            workspace.root,
            'packages/mountaya_client/test/a/b/c_test.dart',
          ),
          root: workspace.root,
        ),
        p.join(workspace.root, 'packages/mountaya_client'),
      );
      expect(
        packageDirectoryOf(
          p.join(workspace.root, 'notes.dart'),
          root: workspace.root,
        ),
        workspace.root,
      );
    });
  });
}
