import 'package:mountaya_tool/src/gates/rules/boundaries.dart';
import 'package:mountaya_tool/src/gates/rules/published_names.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';
import 'package:test/test.dart';

import '../../support/fake_workspace.dart';

const _client = 'packages/mountaya_client';
const _admin = 'packages/mountaya_admin';
const _geo = 'packages/mountaya_geo';
const _navigation = 'packages/mountaya_navigation_flutter';
const _elements = 'packages/mountaya_elements_flutter';

Workspace _workspace(
  Map<String, String> files, {
  List<String> elementsDependencies = const [],
}) => fakeWorkspace({
  _client: purePubspec('mountaya_client'),
  _geo: purePubspec('mountaya_geo', dependencies: ['mountaya_client']),
  _navigation: flutterPubspec('mountaya_navigation_flutter'),
  _elements: flutterPubspec(
    'mountaya_elements_flutter',
    dependencies: elementsDependencies,
  ),
}, files);

List<String> _findings(Workspace workspace, {BoundaryContext? context}) => [
  for (final finding in checkBoundaries(
    workspace,
    context ??
        BoundaryContext(
          published: {
            for (final member in workspace.packages)
              member.name: PublishedNames.read(member.name, member.directory),
          },
          capabilities: const {
            'geo.geodesy.haversine': 'geo',
            'map.engine.patch': 'map',
            'transport.retry.backoff': 'transport',
          },
          fixtureConstants: const {'6371008.8'},
          rendererTypedRules: const {},
        ),
  ).findings)
    finding.toString(),
];

void main() {
  test('refuses what each package imports against its row of the table', () {
    final findings = _findings(
      _workspace({
        '$_client/lib/src/a/rules/a.dart':
            "import 'package:flutter/widgets.dart';\nint a = 1;",
        '$_geo/lib/src/b/rules/b.dart':
            "import 'package:http/http.dart';\nimport 'dart:io';\nint b = 1;",
        '$_geo/lib/src/seams/engines/c.dart': "import 'dart:io';\nint c = 1;",
        '$_navigation/lib/src/d/engines/d.dart': "import 'package:flutter/widgets.dart';\nimport 'package:flutter/services.dart';\nint d = 1;",
        '$_elements/lib/src/e/widgets/e.dart': "import 'package:maplibre_gl/maplibre_gl.dart';\nimport 'package:flutter/material.dart';\nint e = 1;",
        '$_elements/lib/src/renderer/engines/f.dart':
            "import 'package:maplibre_gl/maplibre_gl.dart';\nint f = 1;",
      }),
    );
    expect(
      findings,
      contains(
        contains(
          'a.dart:1: imports `package:flutter/widgets.dart`, and the transport is pure Dart',
        ),
      ),
    );
    expect(
      findings,
      contains(contains('b.dart:1: imports `package:http/http.dart`')),
    );
    expect(findings, contains(contains('b.dart:2: imports `dart:io`')));
    expect(findings, isNot(contains(contains('seams/engines/c.dart'))));
    expect(
      findings,
      contains(contains('d.dart:1: imports `package:flutter/widgets.dart`')),
    );
    expect(findings, isNot(contains(contains('d.dart:2'))));
    expect(
      findings,
      contains(
        contains('e.dart:1: imports `package:maplibre_gl/maplibre_gl.dart`'),
      ),
    );
    expect(
      findings,
      contains(contains('e.dart:2: imports `package:flutter/material.dart`')),
    );
    expect(findings, isNot(contains(contains('renderer/engines/f.dart'))));
  });

  test('refuses the environment outside seams/, a client below the app, and a layer outside the registry', () {
    final findings = _findings(
      _workspace({
        '$_geo/lib/src/a/rules/a.dart': "import 'dart:math';\nDateTime a() => DateTime.now();\nint b() => Random().nextInt(2);\nObject c() => Mountaya;",
        '$_geo/lib/src/seams/engines/clock.dart':
            'DateTime now() => DateTime.now();',
        '$_elements/lib/src/b/widgets/b.dart':
            'Object m() => Mountaya(key: 1);',
        '$_elements/lib/src/renderer/widgets/r.dart':
            'void r(dynamic map) { map.addLineLayer(); }',
        '$_elements/lib/src/renderer/engines/registry.dart':
            'void r(dynamic map) { map.addLineLayer(); }',
      }),
    );
    expect(findings, contains(contains('a.dart:2: reads `DateTime.now`')));
    expect(findings, contains(contains('a.dart:3: names `Random`')));
    expect(
      findings,
      contains(
        contains(
          'a.dart:4: names `Mountaya`, and the geo layer never names the client',
        ),
      ),
    );
    expect(findings, isNot(contains(contains('clock.dart'))));
    expect(findings, contains(contains('b.dart:1: constructs a `Mountaya`')));
    expect(findings, contains(contains('r.dart:1: calls `addLineLayer`')));
    expect(findings, isNot(contains(contains('registry.dart'))));
  });

  test('refuses a dependency, dart:ffi, a stray rule, the negative gate and the native sides', () {
    final workspace = _workspace(
      {
        '$_client/test/a_test.dart': "import 'dart:ffi';\nvoid main() {}",
        'examples/trail/lib/native.dart': "import 'dart:ffi';\nvoid main() {}",
        '$_navigation/lib/src/route/rules/r.dart': 'int r() => 0;',
        '$_navigation/lib/src/guidance/rules/g.dart': 'int g() => 0;',
        '$_elements/lib/src/map/rules/m.dart': 'int m() => 0;',
        '$_elements/test/conformance/map/engine_test.dart':
            "conformance('geo.geodesy.haversine', (c) {});",
        '$_elements/android/src/main/kotlin/P.kt':
            'val radius = 6371008.8 // transport.retry.backoff',
        '$_elements/android/src/main/kotlin/Messages.g.kt':
            'val radius = 6371008.8',
      },
      elementsDependencies: ['provider', 'mountaya_navigation_flutter'],
    );
    final findings = _findings(workspace);
    expect(findings, contains(contains('pubspec.yaml: depends on `provider`')));
    expect(
      findings,
      contains(contains('depends on `mountaya_navigation_flutter`, an edge')),
    );
    expect(findings, contains(contains('a_test.dart:1: imports `dart:ffi`')));
    expect(
      findings,
      contains(
        startsWith('examples/trail/lib/native.dart:1: imports `dart:ffi`'),
      ),
    );
    expect(
      findings,
      contains(
        contains('route/rules/r.dart: a rule in the navigation package'),
      ),
    );
    expect(
      findings,
      contains(
        contains('guidance/rules/g.dart: a rule in the navigation package'),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          'map/rules/m.dart: a rule that names no Flutter or maplibre_gl type',
        ),
      ),
    );
    expect(
      findings,
      contains(contains('guidance/rules/g.dart: a rule that names')),
    );
    expect(
      findings,
      contains(
        contains(
          'engine_test.dart:1: names `geo.geodesy.haversine`, a geo capability',
        ),
      ),
    );
    expect(
      findings,
      contains(
        contains('P.kt:1: names the capability `transport.retry.backoff`'),
      ),
    );
    expect(findings, contains(contains('P.kt:1: writes `6371008.8`')));
    expect(findings, isNot(contains(contains('Messages.g.kt'))));
  });

  test('holds the admin unit to its row, and every other package away from the unit', () {
    final findings = _findings(
      fakeWorkspace(
        {
          _client: purePubspec('mountaya_client'),
          _admin: purePubspec(
            'mountaya_admin',
            dependencies: ['mountaya_client', 'http'],
          ),
          _geo: purePubspec(
            'mountaya_geo',
            dependencies: ['mountaya_client', 'mountaya_admin'],
          ),
          _navigation: flutterPubspec(
            'mountaya_navigation_flutter',
            dependencies: ['mountaya_admin'],
          ),
          _elements: flutterPubspec('mountaya_elements_flutter'),
        },
        {
          '$_admin/lib/src/a/rules/a.dart':
              "import 'package:flutter/foundation.dart';\n"
              "import 'package:mountaya_geo/mountaya_geo.dart';\n"
              "import 'package:http/http.dart';\n"
              "import 'package:mountaya_client/mountaya_client.dart';\n"
              'int a = 1;',
          '$_admin/lib/src/b/engines/b.dart':
              "import 'package:mountaya_client/mountaya_client.dart';\n"
              "final b = Mountaya(credential: Credential.publishable('pk_1'));",
          '$_client/lib/src/c/rules/c.dart': "import 'package:mountaya_admin/mountaya_admin.dart';\nint c = 1;",
          '$_geo/lib/src/d/rules/d.dart': "import 'package:mountaya_admin/mountaya_admin.dart';\nint d = 1;",
          '$_navigation/lib/src/e/engines/e.dart': "import 'package:mountaya_admin/mountaya_admin.dart';\nint e = 1;",
          '$_elements/lib/src/f/engines/f.dart': "import 'package:mountaya_admin/mountaya_admin.dart';\nint f = 1;",
        },
      ),
    );
    expect(
      findings,
      contains(
        contains(
          'a.dart:1: imports `package:flutter/foundation.dart`, and the admin unit is pure Dart',
        ),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          'a.dart:2: imports `package:mountaya_geo/mountaya_geo.dart`, and the admin unit '
          'depends on the core alone',
        ),
      ),
    );
    expect(
      findings,
      contains(
        contains(
          'a.dart:3: imports `package:http/http.dart`, and the admin unit calls through the '
          'client it extends',
        ),
      ),
    );
    expect(findings, isNot(contains(contains('a.dart:4'))));
    expect(findings, contains(contains('b.dart:2: constructs a `Mountaya`')));
    for (final (file, because) in [
      ('c.dart', 'the client depends on no other Mountaya package'),
      ('d.dart', 'Geo depends on the client alone'),
      ('e.dart', 'the admin unit is a server\'s'),
      ('f.dart', 'the admin unit is a server\'s'),
    ]) {
      expect(
        findings,
        contains(
          contains(
            '$file:1: imports `package:mountaya_admin/mountaya_admin.dart`, and $because',
          ),
        ),
      );
    }
    for (final (package, dependency) in [
      ('mountaya_admin', 'http'),
      ('mountaya_geo', 'mountaya_admin'),
      ('mountaya_navigation_flutter', 'mountaya_admin'),
    ]) {
      expect(
        findings,
        contains(
          contains('$package/pubspec.yaml: depends on `$dependency`, an edge'),
        ),
      );
    }
  });

  test('a map runner naming a rule lets it stand in the elements package', () {
    final findings = _findings(
      _workspace({
        '$_elements/lib/src/edit/rules/snap.dart': 'int snap() => 0;',
        '$_elements/test/conformance/map/edit_test.dart':
            "conformance('map.edit.snap', (c) { snap(); });",
      }),
    );
    expect(findings, isNot(contains(contains('snap.dart'))));
  });

  test('distinctiveConstants keeps the numbers with four significant digits or more', () {
    expect(
      distinctiveConstants({
        'a': 0.017453292519943295,
        'b': [1609.344, 0.5, 2.0],
        'c': {'d': 85.051129, 'e': 0.25},
      }),
      {'0.017453292519943295', '1609.344', '85.051129'},
    );
  });

  test('an api: true runner imports the public libraries alone, unless it is exempt', () {
    final workspace = _workspace({
      '$_client/test/conformance/transport/a_test.dart':
          "import 'package:mountaya_client/src/x/rules/x.dart';\n"
          "void main() { conformance('transport.retry.backoff', (c) {}); }",
      '$_client/test/conformance/transport/b_test.dart':
          "import 'package:mountaya_client/src/server/server.dart';\n"
          "void main() { conformance('transport.retry.backoff', (c) {}); }",
      '$_client/test/conformance/transport/c_test.dart':
          "import 'package:mountaya_client/src/x/rules/x.dart';\n"
          "void main() { conformance('transport.internal', (c) {}); }",
    });
    final report = checkBoundaries(
      workspace,
      BoundaryContext(
        publicCapabilities: const {'transport.retry.backoff'},
        runnerExemptions: const {
          'packages/mountaya_client/test/conformance/transport/b_test.dart':
              'because',
          'packages/mountaya_client/test/conformance/transport/gone_test.dart':
              'stale',
        },
      ),
    );
    final findings = [for (final finding in report.findings) '$finding'];
    expect(
      findings,
      contains(
        contains(
          'a_test.dart:1: runs `transport.retry.backoff`, an api: true capability',
        ),
      ),
    );
    expect(findings, isNot(contains(contains('b_test.dart'))));
    expect(findings, isNot(contains(contains('c_test.dart'))));
    expect(
      findings,
      contains(
        contains(
          'the exemption for packages/mountaya_client/test/conformance/transport/gone_test.dart',
        ),
      ),
    );
    expect(
      report.notes,
      contains(contains('b_test.dart imports lib/src/: because')),
    );
  });
}
