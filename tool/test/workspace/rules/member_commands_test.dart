import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:mountaya_tool/src/workspace/rules/member_commands.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

({WorkspaceMember geo, WorkspaceMember navigation, WorkspaceMember tool})
_members() {
  final workspace = fakeWorkspace(
    {
      'packages/mountaya_geo': purePubspec('mountaya_geo'),
      'packages/mountaya_navigation_flutter': flutterPubspec(
        'mountaya_navigation_flutter',
      ),
      'tool': 'name: mountaya_tool\npublish_to: none\nresolution: workspace\n',
    },
    {
      'packages/mountaya_geo/test/conformance/geo/geodesy_test.dart':
          'void main() {}',
      'packages/mountaya_navigation_flutter/test/guidance/rules/plan_test.dart':
          'void main() {}',
    },
  );
  final geo = workspace.member('mountaya_geo');
  final navigation = workspace.member('mountaya_navigation_flutter');
  final tool = workspace.member('mountaya_tool');
  if (geo == null || navigation == null || tool == null) {
    throw StateError('the fake workspace lost a member');
  }
  return (geo: geo, navigation: navigation, tool: tool);
}

void main() {
  _exactPins();
  test('a pure member runs dart and a Flutter member runs flutter', () {
    final (:geo, :navigation, tool: _) = _members();
    expect(memberCommand(geo, WorkspaceStep.test).display, 'dart test');
    expect(
      memberCommand(navigation, WorkspaceStep.test).display,
      'flutter test',
    );
    expect(
      memberCommand(geo, WorkspaceStep.analyze).display,
      'dart analyze --fatal-infos',
    );
  });

  test('conformance runs test/conformance/ where a member has one', () {
    final (:geo, :navigation, tool: _) = _members();
    expect(
      memberCommand(geo, WorkspaceStep.conformance).display,
      'dart test test/conformance',
    );
    expect(
      memberCommand(navigation, WorkspaceStep.conformance).skipped,
      isNotNull,
    );
  });

  test('a member with no tests and a private member are skipped where the step needs them', () {
    final (geo: _, :navigation, :tool) = _members();
    expect(
      memberCommand(tool, WorkspaceStep.test).skipped,
      contains('no test/'),
    );
    expect(
      memberCommand(tool, WorkspaceStep.publish).skipped,
      contains('never published'),
    );
    expect(
      memberCommand(navigation, WorkspaceStep.publish).display,
      'flutter pub publish --dry-run',
    );
  });
}

void _exactPins() {
  test('a dry run whose every warning is an exact pin between the packages passes', () {
    const pin =
        '* Your dependency on "mountaya_client" should allow more than one version. For example:\n';
    expect(warnsOnExactPinsAlone('${pin}Package has 1 warning.\n'), isTrue);
    expect(
      warnsOnExactPinsAlone('$pin* Another thing.\nPackage has 2 warnings.\n'),
      isFalse,
    );
    expect(warnsOnExactPinsAlone('Package has 0 warnings.\n'), isFalse);
  });
}
