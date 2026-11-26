import 'package:mountaya_tool/src/gates/rules/file_structure.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

const _geo = 'packages/mountaya_geo';

List<String> _findings(Map<String, String> files) {
  final workspace = fakeWorkspace({_geo: purePubspec('mountaya_geo')}, files);
  return [
    for (final finding in checkFileStructure(workspace).findings)
      finding.toString(),
  ];
}

void main() {
  test('a package laid out by the law passes', () {
    expect(
      _findings({
        '$_geo/lib/mountaya_geo.dart': "export 'src/camera/camera.dart';",
        '$_geo/lib/src/camera/camera.dart': "export 'rules/fit.dart' show fit;",
        '$_geo/lib/src/camera/rules/fit.dart': 'double fit() => 0;',
        '$_geo/test/camera/rules/fit_test.dart': 'void main() {}',
        '$_geo/test/conformance/geo/camera_test.dart': 'void main() {}',
        '$_geo/lib/src/generated/tokens.dart': 'const a = 1;',
      }),
      isEmpty,
    );
  });

  test('refuses a kind outside the package\'s set, a nested directory and a file beside the kinds', () {
    final findings = _findings({
      '$_geo/lib/src/camera/camera.dart': "export 'rules/fit.dart' show fit;",
      '$_geo/lib/src/camera/rules/fit.dart': 'double fit() => 0;',
      '$_geo/lib/src/camera/widgets/map.dart': 'class Map {}',
      '$_geo/lib/src/camera/helpers/x.dart': 'int x = 1;',
      '$_geo/lib/src/camera/rules/deep/y.dart': 'int y = 1;',
      '$_geo/lib/src/camera/loose.dart': 'int loose = 1;',
      '$_geo/lib/src/rules/z.dart': 'int z = 1;',
    });
    expect(
      findings,
      contains(contains('`widgets` is not a kind mountaya_geo uses')),
    );
    expect(findings, contains(contains('`helpers` is not a kind')));
    expect(findings, contains(contains('nothing nests below')));
    expect(
      findings,
      contains(
        contains('loose.dart: a file under a topic sits in a kind directory'),
      ),
    );
    expect(
      findings,
      contains(contains('`rules` is a kind, and a kind sits under a topic')),
    );
  });

  test('refuses a file named after none of its declarations and a topic with no library', () {
    final findings = _findings({
      '$_geo/lib/src/camera/rules/fit.dart': 'double zoomFor() => 0;',
    });
    expect(
      findings,
      contains(
        contains(
          'named after none of its declarations (zoomFor): name it `zoom_for.dart`',
        ),
      ),
    );
    expect(
      findings,
      contains(contains('the topic has no library of its own, `camera.dart`')),
    );
  });

  test('accepts part in a sealed or abstract final family whose parts declare its members', () {
    final findings = _findings({
      '$_geo/lib/src/geojson/geojson.dart':
          "export 'contracts/geojson.dart' show Geometry;",
      '$_geo/lib/src/geojson/contracts/geojson.dart':
          "part 'point.dart';\ntypedef Position = List<double>;\n"
          'sealed class Geometry {}',
      '$_geo/lib/src/geojson/contracts/point.dart':
          "part of 'geojson.dart';\nfinal class Point extends Geometry {}",
      '$_geo/lib/src/profile/profile.dart':
          "export 'contracts/plot.dart' show Plot;",
      '$_geo/lib/src/profile/contracts/plot.dart':
          "part 'line.dart';\npart 'steep_line.dart';\n"
          'abstract final class Plot {}',
      '$_geo/lib/src/profile/contracts/line.dart':
          "part of 'plot.dart';\nfinal class Line implements Plot {}",
      '$_geo/lib/src/profile/contracts/steep_line.dart':
          "part of 'plot.dart';\nfinal class SteepLine extends Line {}\n"
          'int _steepness = 1;',
    });
    expect(findings, isEmpty);
  });

  test('refuses part in a library that roots no closed family', () {
    final findings = _findings({
      '$_geo/lib/src/profile/profile.dart':
          "export 'contracts/plot.dart' show Plot;",
      '$_geo/lib/src/profile/contracts/plot.dart':
          "part 'line.dart';\nabstract class Plot {}\nfinal class Other {}",
      '$_geo/lib/src/profile/contracts/line.dart':
          "part of 'plot.dart';\nfinal class Line extends Plot {}",
    });
    expect(findings, hasLength(1));
    expect(
      findings.single,
      contains(
        'profile/contracts/plot.dart:1: `part` is for a closed family alone, a library whose '
        'own declaration is `sealed` or `abstract final`',
      ),
    );
  });

  test(
    'refuses a part that declares no member of the family, or names no file',
    () {
      final findings = _findings({
        '$_geo/lib/src/profile/profile.dart':
            "export 'contracts/plot.dart' show Plot;",
        '$_geo/lib/src/profile/contracts/plot.dart':
            "part 'line.dart';\npart 'stray.dart';\npart 'gone.dart';\n"
            'sealed class Plot {}',
        '$_geo/lib/src/profile/contracts/line.dart':
            "part of 'plot.dart';\nfinal class Line extends Plot {}",
        '$_geo/lib/src/profile/contracts/stray.dart':
            "part of 'plot.dart';\nfinal class Stray {}",
      });
      expect(findings, hasLength(2));
      expect(
        findings,
        contains(
          contains(
            "plot.dart:2: `part 'stray.dart'` declares no member of `Plot`",
          ),
        ),
      );
      expect(
        findings,
        contains(
          contains("plot.dart:3: `part 'gone.dart'` names no file beside"),
        ),
      );
    },
  );

  test(
    'exempts the tests of the printed surface as a whole from the mirror rule',
    () {
      final findings = _findings({
        '$_geo/lib/mountaya_geo.dart': "export 'src/camera/camera.dart';",
        '$_geo/lib/src/camera/camera.dart': "export 'rules/fit.dart' show fit;",
        '$_geo/lib/src/camera/rules/fit.dart': 'double fit() => 0;',
        '$_geo/lib/src/generated/tokens.dart': 'const a = 1;',
        '$_geo/test/generated/decoding_test.dart': 'void main() {}',
        '$_geo/test/generated/support.dart': '',
        '$_geo/test/generation/decoding_test.dart': 'void main() {}',
      });
      expect(findings, hasLength(1));
      expect(
        findings.single,
        contains(
          'test/generation/decoding_test.dart: no library at the mirrored path',
        ),
      );
    },
  );

  test('a topic library exports its own files with show, and the barrel exports topic libraries', () {
    final findings = _findings({
      '$_geo/lib/mountaya_geo.dart': "export 'src/camera/rules/fit.dart';",
      '$_geo/lib/src/camera/camera.dart':
          "export 'rules/fit.dart';\nint stray = 1;",
      '$_geo/lib/src/camera/rules/fit.dart': 'double fit() => 0;',
    });
    expect(
      findings,
      contains(contains('the barrel exports `src/camera/rules/fit.dart`')),
    );
    expect(
      findings,
      contains(contains('exports `rules/fit.dart` without `show`')),
    );
    expect(
      findings,
      contains(contains('a topic\'s own library declares nothing: `stray`')),
    );
  });

  test('refuses an empty directory, a public library below lib/, and a test with no library', () {
    final findings = _findings({
      '$_geo/lib/extra/more.dart': '',
      '$_geo/lib/src/camera/contracts/': '',
      '$_geo/test/camera/rules/zoom_test.dart': 'void main() {}',
      '$_geo/test/camera/rules/support.dart': '',
    });
    expect(
      findings,
      contains(
        contains('lib/extra: a public library sits directly under lib/'),
      ),
    );
    expect(
      findings,
      contains(contains('lib/src/camera/contracts: an empty directory')),
    );
    expect(findings, contains(contains('no library at the mirrored path')));
    expect(
      findings,
      contains(contains('support.dart: a file under test/ is a test')),
    );
  });

  test('leaves printed files alone, and lets a barrier library gather names across topics', () {
    final findings = _findings({
      '$_geo/lib/mountaya_geo.dart':
          "export 'src/server/server_stub.dart'\n"
          "    if (dart.library.ui) 'src/server/server_stub.dart'\n"
          "    if (dart.library.io) 'src/server/server.dart';",
      '$_geo/lib/rest_schema.dart':
          '// GENERATED FILE. DO NOT EDIT.\nclass loose_name {}',
      '$_geo/lib/src/server/server.dart':
          "export '../keys/contracts/secret_key.dart' show SecretKey;",
      '$_geo/lib/src/server/server_stub.dart': '',
      '$_geo/lib/src/keys/keys.dart':
          "export 'contracts/secret_key.dart' show SecretKey;",
      '$_geo/lib/src/keys/contracts/secret_key.dart': 'class SecretKey {}',
      '$_geo/lib/src/seams/seams.dart': '',
      '$_geo/lib/src/seams/pigeon/messages.g.dart': 'class X {}',
      '$_geo/lib/src/seams/engines/clock.dart': 'class Clock {}',
    });
    expect(findings, isEmpty);
  });
}
