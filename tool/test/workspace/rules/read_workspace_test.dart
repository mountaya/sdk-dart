import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  test(
    'reads the members the root lists, each with its runner and dependencies',
    () {
      final workspace = fakeWorkspace({
        'packages/mountaya_client': purePubspec('mountaya_client'),
        'packages/mountaya_elements_flutter': flutterPubspec(
          'mountaya_elements_flutter',
          dependencies: ['mountaya_client'],
        ),
        'tool':
            'name: mountaya_tool\npublish_to: none\nresolution: workspace\n',
      }, const {});
      expect(
        [for (final member in workspace.members) member.name],
        ['mountaya_client', 'mountaya_elements_flutter', 'mountaya_tool'],
      );
      final elements = workspace.member('mountaya_elements_flutter');
      expect(elements?.usesFlutter, isTrue);
      expect(
        elements?.dependencies,
        containsAll(['flutter', 'mountaya_client']),
      );
      expect(workspace.member('mountaya_client')?.usesFlutter, isFalse);
      expect(
        [for (final member in workspace.packages) member.name],
        ['mountaya_client', 'mountaya_elements_flutter'],
      );
    },
  );

  test('locates the root from a directory inside it', () {
    final workspace = fakeWorkspace(
      {'packages/mountaya_geo': purePubspec('mountaya_geo')},
      {'packages/mountaya_geo/lib/src/camera/': ''},
    );
    final inside = p.join(
      workspace.root,
      'packages',
      'mountaya_geo',
      'lib',
      'src',
      'camera',
    );
    expect(locateWorkspaceRoot(inside), workspace.root);
  });

  test('refuses a member with no pubspec', () {
    final workspace = fakeWorkspace({
      'packages/mountaya_geo': purePubspec('mountaya_geo'),
    }, const {});
    final root = workspace.root;
    expect(
      () => readWorkspace(
        p.join(root, 'packages', 'mountaya_geo', '..', '..', 'missing'),
      ),
      throwsA(anything),
    );
  });
}
