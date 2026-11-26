import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:yaml/yaml.dart';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';
import 'language_exemptions.dart';

/// The lint every package's analysis options name, which documents its public members.
const String apiDocsLint = 'public_member_api_docs';

/// Reads every hand-written Dart file of [workspace], tests and tools included, for what no
/// analyzer lint refuses (SPEC.md section 7): a `!` null assertion, `late` on a field that is not
/// final, `print`, `debugPrint`, and `dart:developer`'s `log`; and each published package's
/// `analysis_options.yaml` for [apiDocsLint], which a package that dropped it would pass the
/// analyzer without.
GateReport checkLanguage(Workspace workspace) {
  final files = handWrittenDartFiles(workspace);
  final options = [
    for (final member in workspace.packages)
      File(member.resolve('analysis_options.yaml')),
  ];
  final findings = <Finding>[
    for (final file in files)
      ...languageFindings(DartSource.read(file), workspace.relative(file)),
    for (final file in options)
      ...apiDocsFindings(
        file.existsSync() ? file.readAsStringSync() : null,
        workspace.relative(file.path),
      ),
  ];
  final exempt = [
    for (final MapEntry(key: path, value: names) in languageExemptions.entries)
      for (final MapEntry(key: name, value: sentence) in names.entries)
        'exempt `$name` in $path: $sentence',
  ];
  return GateReport(
    gate: 'lint:language',
    checked:
        '${files.length} hand-written files checked, tests and tools included, and the '
        'analysis options of ${options.length} packages; ${exempt.length} exempt',
    findings: findings,
    notes: exempt,
  );
}

/// What [options], the text of a package's `analysis_options.yaml` printed as [path], or `null`
/// where the package has none, leaves out of the rule every package keeps: [apiDocsLint] among
/// the rules its `linter:` enables, a list item or a key set to `true`.
List<Finding> apiDocsFindings(String? options, String path) {
  const message =
      'names no `$apiDocsLint` among its linter rules: every package documents its public '
      'members, which `lint:analyze` holds at --fatal-infos only where the rule is on';
  if (options == null) {
    return [
      Finding(
        path,
        'is missing: every package publishes its own analysis options',
      ),
    ];
  }
  final Object? document;
  try {
    document = loadYaml(options);
  } on YamlException catch (error) {
    return [Finding(path, 'does not read as YAML: ${error.message}')];
  }
  final rules = switch (document) {
    {'linter': {'rules': final Object? rules}} => rules,
    _ => null,
  };
  final enabled = switch (rules) {
    final List<Object?> list => list.contains(apiDocsLint),
    final Map<Object?, Object?> map => map[apiDocsLint] == true,
    _ => false,
  };
  return enabled ? const [] : [Finding(path, message)];
}

/// What [source], printed as [path], writes that the conventions refuse, but a name [exemptions]
/// lets through in that file, `languageExemptions` by default.
List<Finding> languageFindings(
  DartSource source,
  String path, {
  Map<String, Map<String, String>> exemptions = languageExemptions,
}) {
  final visitor = _LanguageVisitor(
    source,
    path,
    exempt: exemptions[path]?.keys.toSet() ?? const {},
  );
  source.unit.accept(visitor);
  return visitor.findings;
}

final class _LanguageVisitor extends RecursiveAstVisitor<void> {
  _LanguageVisitor(this.source, this.path, {required this.exempt}) {
    for (final import in source.imports) {
      if (import.uri == 'dart:developer') {
        if (import.prefix case final prefix?) {
          developerPrefixes.add(prefix);
        } else {
          importsDeveloperBare = true;
        }
      }
    }
  }

  final DartSource source;
  final String path;

  /// The names this file may write, each with its sentence in `languageExemptions`.
  final Set<String> exempt;
  final List<Finding> findings = [];
  final Set<String> developerPrefixes = {};
  bool importsDeveloperBare = false;

  void find(AstNode node, String message) =>
      findings.add(Finding(path, message, line: source.lineOf(node.offset)));

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.operator.type == TokenType.BANG) {
      find(
        node,
        '`!` asserts a value is not null with no message: narrow it with a pattern or a local, '
        'or fail with a sentence',
      );
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitNullAssertPattern(NullAssertPattern node) {
    find(
      node,
      '`!` in a pattern asserts a value is not null with no message: match `?` instead',
    );
    super.visitNullAssertPattern(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (node.fields.isLate && !node.fields.isFinal) {
      find(
        node,
        '`late` on a field that is not final is a null check deferred to run time',
      );
    }
    super.visitFieldDeclaration(node);
  }

  @override
  void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node) {
    if (node.variables.isLate && !node.variables.isFinal) {
      find(
        node,
        '`late` on a variable that is not final is a null check deferred to run time',
      );
    }
    super.visitTopLevelVariableDeclaration(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    final target = node.target;
    if (target == null && name == 'print') {
      find(
        node,
        '`print` writes into a consumer\'s output: there is no logging here',
      );
    }
    final isDeveloperLog =
        name == 'log' &&
        ((target == null && importsDeveloperBare) ||
            (target is SimpleIdentifier &&
                developerPrefixes.contains(target.name)));
    if (isDeveloperLog) {
      find(
        node,
        '`dart:developer`\'s `log` writes into a consumer\'s output: there is no logging here',
      );
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == 'debugPrint' && !exempt.contains('debugPrint')) {
      find(
        node,
        '`debugPrint` writes into a consumer\'s output: there is no logging here',
      );
    }
    super.visitSimpleIdentifier(node);
  }
}
