import 'package:mountaya_tool/src/gates/rules/published_names.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

void main() {
  test('follows the barrel through each topic library, its show and hide, and its parts', () {
    final workspace = fakeWorkspace(
      {'packages/mountaya_geo': purePubspec('mountaya_geo')},
      {
        'packages/mountaya_geo/lib/mountaya_geo.dart': "export 'src/camera/camera.dart';\nexport 'src/shapes/shapes.dart' hide Hidden;",
        'packages/mountaya_geo/lib/src/camera/camera.dart':
            "export 'rules/fit.dart' show fit, Fitted;",
        'packages/mountaya_geo/lib/src/camera/rules/fit.dart': 'double fit() => 0;\nclass Fitted {}\nclass Unshown {}\nclass _Private {}',
        'packages/mountaya_geo/lib/src/shapes/shapes.dart':
            "export 'contracts/shape.dart';",
        'packages/mountaya_geo/lib/src/shapes/contracts/shape.dart':
            "part 'circle.dart';\nsealed class Shape {}\nclass Hidden {}",
        'packages/mountaya_geo/lib/src/shapes/contracts/circle.dart':
            "part of 'shape.dart';\nfinal class Circle extends Shape {}",
      },
    );
    final directory = p.join(workspace.root, 'packages', 'mountaya_geo');
    final published = PublishedNames.read('mountaya_geo', directory);
    expect(published.names, {'fit', 'Fitted', 'Shape', 'Circle'});
    expect(
      published.publishes(
        p.join(directory, 'lib', 'src', 'shapes', 'contracts', 'circle.dart'),
        'Circle',
      ),
      isTrue,
    );
    expect(published.declaredUnder(p.join(directory, 'lib', 'src', 'camera')), {
      'fit',
      'Fitted',
    });
  });
}
