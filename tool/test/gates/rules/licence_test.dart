import 'dart:io';

import 'package:mountaya_tool/src/gates/rules/licence.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  test(
    'holds every copy to sdk-typescript\'s bytes, and notes its absence',
    () {
      final workspace = fakeWorkspace(
        {'packages/mountaya_geo': purePubspec('mountaya_geo')},
        {
          'LICENSE.txt': 'english',
          'LICENCE.fr.txt': 'français',
          'packages/mountaya_geo/LICENSE': 'english, edited',
          'packages/mountaya_geo/LICENCE.fr.txt': 'français',
          'examples/LICENSE': 'MIT, edited',
          'typescript/LICENSE.txt': 'english',
          'typescript/LICENCE.fr.txt': 'français',
          'typescript/examples/LICENSE': 'MIT',
        },
      );
      final typescript = p.join(workspace.root, 'typescript');
      final report = checkLicence(workspace, typescript: typescript);
      expect(
        [for (final finding in report.findings) '$finding'],
        [
          contains(
            'examples/LICENSE: differs from sdk-typescript\'s examples/LICENSE',
          ),
          contains(
            'packages/mountaya_geo/LICENSE: differs from sdk-typescript\'s LICENSE.txt',
          ),
        ],
      );
      expect(report.checked, startsWith('5 copies of the licence'));

      Directory(typescript).deleteSync(recursive: true);
      File(p.join(workspace.root, 'LICENCE.fr.txt')).deleteSync();
      File(p.join(workspace.root, 'examples', 'LICENSE')).deleteSync();
      final absent = checkLicence(workspace, typescript: typescript);
      expect(
        [for (final finding in absent.findings) '$finding'],
        [
          contains('LICENCE.fr.txt: the licence is missing'),
          'examples/LICENSE: the licence is missing: copy sdk-typescript\'s examples/LICENSE '
              'here',
        ],
      );
      expect(absent.notes, [contains('is not checked out')]);
    },
  );
}
