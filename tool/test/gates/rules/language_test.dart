import 'dart:io';

import 'package:mountaya_tool/src/gates/rules/dart_source.dart';
import 'package:mountaya_tool/src/gates/rules/language.dart';
import 'package:mountaya_tool/src/gates/rules/language_exemptions.dart';
import 'package:mountaya_tool/src/workspace/rules/read_workspace.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

List<String> _findings(String text) => [
  for (final finding in languageFindings(
    DartSource.parse('/a.dart', text),
    'a.dart',
  ))
    finding.toString(),
];

void main() {
  test('refuses a null assertion in an expression and in a pattern', () {
    expect(_findings('int f(int? x) => x! + 1;'), [
      contains('a.dart:1: `!` asserts'),
    ]);
    expect(_findings('void f(Object? x) { if (x case final int y!) {} }'), [
      contains('in a pattern'),
    ]);
  });

  test('refuses late on a mutable field, and accepts late final', () {
    expect(_findings('class A { late int x; }'), [
      contains('`late` on a field'),
    ]);
    expect(_findings('class A { late final int x; }'), isEmpty);
    expect(_findings('late int counter;'), [contains('`late` on a variable')]);
  });

  test('refuses print, debugPrint and dart:developer log, and nothing else of those names', () {
    expect(_findings('void f() { print(1); }'), [contains('`print`')]);
    expect(
      _findings(
        'void f(void Function(String?, {int? wrapWidth}) debugPrint) { debugPrint(""); }',
      ),
      isNotEmpty,
    );
    expect(_findings("import 'dart:developer';\nvoid f() { log('x'); }"), [
      contains('`log`'),
    ]);
    expect(
      _findings("import 'dart:developer' as dev;\nvoid f() { dev.log('x'); }"),
      [contains('`log`')],
    );
    expect(_findings("import 'dart:math';\nvoid f() { log(2); }"), isEmpty);
    expect(_findings('void f(StringSink out) { out.print(1); }'), isEmpty);
    expect(_findings('bool f(bool a) => !a;'), isEmpty);
  });

  test('lets a name through in the file its exemption names, and nowhere '
      'else', () {
    const exemptions = {
      'b.dart': {'debugPrint': 'The one report a debug build writes.'},
    };
    List<String> findingsIn(String path) => [
      for (final finding in languageFindings(
        DartSource.parse('/$path', 'void f() { debugPrint(""); print(1); }'),
        path,
        exemptions: exemptions,
      ))
        finding.toString(),
    ];
    expect(findingsIn('b.dart'), [contains('`print`')]);
    expect(findingsIn('a.dart'), [
      contains('`debugPrint`'),
      contains('`print`'),
    ]);
  });

  test('every exemption names a file that exists and writes its name', () {
    final root = locateWorkspaceRoot();
    if (root == null) fail('no workspace above ${Directory.current.path}');
    for (final MapEntry(key: path, value: names)
        in languageExemptions.entries) {
      final file = File(p.join(root, path));
      expect(file.existsSync(), isTrue, reason: path);
      for (final name in names.keys) {
        expect(file.readAsStringSync(), contains(name), reason: '$path: $name');
      }
    }
  });

  group('a package\'s analysis options', () {
    List<String> options(String? text) => [
      for (final finding in apiDocsFindings(text, 'p/analysis_options.yaml'))
        finding.toString(),
    ];

    test('pass where the linter enables public_member_api_docs', () {
      expect(
        options('''
include: package:lints/recommended.yaml

linter:
  rules:
    - avoid_print
    - public_member_api_docs
'''),
        isEmpty,
      );
      expect(
        options('''
linter:
  rules:
    public_member_api_docs: true
    avoid_print: false
'''),
        isEmpty,
      );
    });

    test('fail where the rule is dropped or turned off', () {
      final dropped = [
        contains('p/analysis_options.yaml: names no `public_member_api_docs`'),
      ];
      expect(
        options('''
linter:
  rules:
    - avoid_print
'''),
        dropped,
      );
      expect(
        options('''
linter:
  rules:
    public_member_api_docs: false
'''),
        dropped,
      );
      expect(options('include: package:flutter_lints/flutter.yaml\n'), dropped);
      expect(options(''), dropped);
    });

    test('fail where the file is missing or does not read', () {
      expect(options(null), [contains('is missing')]);
      expect(options('linter: [rules'), [contains('does not read as YAML')]);
    });

    test('of every package of the workspace pass as they stand', () {
      final root = locateWorkspaceRoot();
      if (root == null) fail('no workspace above ${Directory.current.path}');
      for (final package in [
        'mountaya_client',
        'mountaya_geo',
        'mountaya_navigation_flutter',
        'mountaya_elements_flutter',
      ]) {
        final file = File(
          p.join(root, 'packages', package, 'analysis_options.yaml'),
        );
        expect(options(file.readAsStringSync()), isEmpty, reason: package);
      }
    });
  });
}
