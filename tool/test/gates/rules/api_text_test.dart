import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:mountaya_tool/src/gates/engines/workspace_analysis.dart';
import 'package:mountaya_tool/src/gates/rules/api_text.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A package of [files] in a temporary directory, removed when the test ends, resolving
/// `package:meta` where this tool's own resolution finds it.
Future<Directory> _package(Map<String, String> files) async {
  final root = Directory.systemTemp.createTempSync('mountaya_api_text_');
  addTearDown(() => root.deleteSync(recursive: true));
  final meta = await Isolate.resolvePackageUri(
    Uri.parse('package:meta/meta.dart'),
  );
  if (meta == null) fail('package:meta does not resolve from the tool');
  File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
    'name: example\nenvironment:\n  sdk: ^3.10.0\ndependencies:\n  meta: any\n',
  );
  File(p.join(root.path, '.dart_tool', 'package_config.json'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      jsonEncode({
        'configVersion': 2,
        'packages': [
          {
            'name': 'meta',
            'rootUri': meta.resolve('..').toString(),
            'packageUri': 'lib/',
            'languageVersion': '3.5',
          },
          {
            'name': 'example',
            'rootUri': '../',
            'packageUri': 'lib/',
            'languageVersion': '3.10',
          },
        ],
      }),
    );
  for (final MapEntry(:key, :value) in files.entries) {
    File(p.join(root.path, key))
      ..createSync(recursive: true)
      ..writeAsStringSync(value);
  }
  return root;
}

void main() {
  test('a declaration `@internal` scopes to its package is left out', () async {
    final root = await _package({
      'lib/example.dart': "export 'src/thing.dart' show Thing;\n",
      'lib/src/thing.dart': '''
import 'package:meta/meta.dart';

final class Thing {
  Thing(this.shown, this._hidden);

  @internal
  Thing.internal() : shown = 0, _hidden = 0;

  final int shown;

  @internal
  final int hiddenField = 1;

  final int _hidden;

  int get read => _hidden;

  @internal
  int get hiddenGetter => _hidden;

  @internal
  set hiddenSetter(int value) {}

  void say() {}

  @internal
  void hiddenMethod() {}

  @internal
  static const int hiddenConstant = 2;
}
''',
    });
    final analysis = WorkspaceAnalysis.open([root.path]);
    addTearDown(analysis.close);
    final library =
        await analysis.library(root.path, 'package:example/example.dart') ??
        fail('the example does not resolve');
    final printed = exportedApi(library);
    expect(printed, [
      'final class Thing',
      '  constructor Thing(int shown, int _hidden)',
      '  field int shown',
      '  getter int get read',
      '  method void say()',
    ]);
  });
}
