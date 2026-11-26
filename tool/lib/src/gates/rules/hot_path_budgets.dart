import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';

/// The name this SDK is listed under in a hot path's `sdks`.
const String hotPathSdk = 'dart';

/// The SDKs a hot path may be listed for, and nothing else.
const List<String> hotPathSdks = ['typescript', 'dart', 'swift', 'kotlin'];

/// One hot path of the contract's `sdk/hot-paths.yaml`: its kebab-case [id], the [sdks] that
/// budget it, and the sentence saying what its budget [holds].
typedef HotPath = ({String id, List<String> sdks, String holds});

/// The start of a budget test's title, with the id of the hot path it budgets captured.
final RegExp budgetTitle = RegExp(
  r'^hot-path budget ([a-z][a-z0-9]*(?:-[a-z0-9]+)*):',
);

/// The runners whose call is a test, and the one whose call holds tests.
const Set<String> _testRunners = {'test', 'testWidgets'};
const String _groupRunner = 'group';

/// The calls that assert, whose matcher a budget test passes its constant to.
const Set<String> _assertions = {'expect', 'expectLater'};

/// The constant a budget test of the hot path [id] asserts against: its words in lowerCamelCase
/// and `Budget`, `profileCursorBudget` for `profile-cursor`, as Effective Dart names a constant.
String budgetConstantOf(String id) {
  final words = id.split('-');
  return [
    words.first,
    for (final word in words.skip(1))
      if (word.isNotEmpty) '${word[0].toUpperCase()}${word.substring(1)}',
    'Budget',
  ].join();
}

/// The hot paths `sdk/hot-paths.yaml` lists, read from its [text]: under `paths:`, each an `id`
/// in kebab case, unique, the `sdks` that budget it drawn from [hotPathSdks], and the sentence it
/// `holds`.
///
/// Throws a [FormatException] for a document of any other shape, since a list misread would hold
/// this SDK to nothing.
List<HotPath> readHotPaths(String text) {
  final Object? document;
  try {
    document = loadYaml(text);
  } on YamlException catch (error) {
    throw FormatException('does not read as YAML: ${error.message}');
  }
  final paths = switch (document) {
    {'paths': final List<Object?> paths} => paths,
    _ => throw const FormatException('holds no `paths:` list'),
  };
  final read = <HotPath>[];
  for (final (index, entry) in paths.indexed) {
    final (id, sdks, holds) = switch (entry) {
      {
        'id': final String id,
        'sdks': final List<Object?> sdks,
        'holds': final String holds,
      } =>
        (id, sdks, holds),
      _ => throw FormatException(
        'entry ${index + 1} is no mapping of an `id`, its `sdks` and the sentence it `holds`',
      ),
    };
    if (budgetTitle.firstMatch('hot-path budget $id:')?.group(1) != id) {
      throw FormatException('`$id` is no kebab-case id');
    }
    if (read.any((path) => path.id == id)) {
      throw FormatException('`$id` is listed twice');
    }
    final named = [for (final sdk in sdks) '$sdk'];
    for (final sdk in named) {
      if (!hotPathSdks.contains(sdk)) {
        throw FormatException(
          '`$id` names `$sdk` among its sdks, where they are drawn from '
          '${hotPathSdks.join(', ')}',
        );
      }
    }
    read.add((id: id, sdks: named, holds: holds.trim()));
  }
  return read;
}

/// One budget test as a scan reads it: the hot path its title names, where it is, whether its
/// body passes the hot path's constant to a matcher, whether its file declares that constant,
/// and whether it is switched off.
typedef BudgetTest = ({
  String id,
  String path,
  int line,
  String title,
  bool asserted,
  bool declared,
  bool switchedOff,
});

/// Whether [test] holds its hot path: it asserts against a constant its file declares, and it
/// runs.
bool holdsBudget(BudgetTest test) =>
    test.asserted && test.declared && !test.switchedOff;

/// Every budget test of [source], printed as [path]: each call of `test` or `testWidgets` whose
/// title opens `hot-path budget <id>:`, the text before a title's first interpolation being read,
/// parsed rather than matched as text, so a title in a comment or in a string names nothing.
///
/// A budget test asserts when its body passes `<id>Budget` ([budgetConstantOf]) within the
/// matcher of an `expect` or `expectLater`, its second argument; its constant is declared when
/// the file declares it `const` at the top level; and it is switched off by a `skip:` that is not
/// `false` on its own call or on a `group` around it, at any depth, or by a `@Skip` on the
/// library.
List<BudgetTest> budgetTestsIn(DartSource source, String path) {
  final declared = {
    for (final declaration in source.unit.declarations)
      if (declaration case TopLevelVariableDeclaration(:final variables)
          when variables.isConst)
        for (final variable in variables.variables) variable.name.lexeme,
  };
  final skipsLibrary = source.unit.directives.any(
    (directive) =>
        directive.metadata.any((annotation) => annotation.name.name == 'Skip'),
  );
  final visitor = _BudgetTests(
    source,
    path,
    declared,
    skipsLibrary: skipsLibrary,
  );
  source.unit.accept(visitor);
  return visitor.found;
}

/// The test files a budget test may live in: every `*_test.dart` under each member's `test/` and
/// `integration_test/`, the tool package's among them, and each consumer's, printed files left
/// out, absolute and sorted.
List<String> budgetTestFiles(Workspace workspace) {
  final roots = [
    for (final member in workspace.members) member.directory,
    ...consumerDirectories(workspace),
  ];
  return [
    for (final root in roots)
      for (final directory in const ['test', 'integration_test'])
        for (final file in filesUnder(p.join(root, directory)))
          if (file.endsWith('_test.dart') &&
              !isPrinted(workspace.relative(file), root: workspace.root))
            file,
  ]..sort();
}

/// Holds every hot path the contract lists for this SDK to a live budget test (SPEC.md section
/// 7): one that runs and asserts its count against the constant its file declares.
///
/// [listed] is the contract's list, `null` where the checkout is absent, read from [contract], the
/// file as a finding names it. It fails on a hot path listed for this SDK with no live budget
/// test, on a budget test naming a hot path the contract does not list for this SDK, on one that
/// asserts nothing against its constant, on one whose file declares no such constant, and on one
/// switched off. Where [listed] is `null`, the budget tests are held to their constants alone,
/// and [absent] is the finding the absence is, where the run requires the checkout.
GateReport checkHotPathBudgets(
  Workspace workspace, {
  required List<HotPath>? listed,
  String contract = '../schemas/sdk/hot-paths.yaml',
  Finding? absent,
}) {
  final files = budgetTestFiles(workspace);
  final budgets = [
    for (final file in files)
      ...budgetTestsIn(DartSource.read(file), workspace.relative(file)),
  ];
  final findings = <Finding>[?absent];
  final notes = <String>[];
  for (final test in budgets) {
    final constant = budgetConstantOf(test.id);
    if (!test.asserted) {
      findings.add(
        Finding(
          test.path,
          '`${test.title}` asserts nothing against `$constant`: pass it to the matcher of an '
          '`expect`, so the title\'s promise is the assertion\'s',
          line: test.line,
        ),
      );
    }
    if (!test.declared) {
      findings.add(
        Finding(
          test.path,
          '`${test.title}` stands in a file that declares no top-level `const $constant`: '
          'declare the number beside the subject it budgets',
          line: test.line,
        ),
      );
    }
    if (test.switchedOff) {
      findings.add(
        Finding(
          test.path,
          '`${test.title}` is switched off, and a budget that does not run holds nothing',
          line: test.line,
        ),
      );
    }
  }
  final ours = listed == null
      ? null
      : {
          for (final path in listed)
            if (path.sdks.contains(hotPathSdk)) path.id,
        };
  if (ours == null) {
    notes.add(
      'the contract\'s list of hot paths is absent, so each budget test is held to its '
      'constant alone',
    );
  } else {
    final held = {
      for (final test in budgets)
        if (holdsBudget(test)) test.id,
    };
    for (final id in ours) {
      if (held.contains(id)) continue;
      findings.add(
        Finding(
          contract,
          '`$id` is listed for $hotPathSdk with no live budget test: write one beside its '
          'subject, titled `hot-path budget $id:`, asserting a count against a top-level '
          '`const ${budgetConstantOf(id)}`',
        ),
      );
    }
    for (final test in budgets) {
      if (ours.contains(test.id)) continue;
      findings.add(
        Finding(
          test.path,
          '`${test.title}` names `${test.id}`, which the contract does not list for '
          '$hotPathSdk: list it in schemas\' sdk/hot-paths.yaml with the sentence its budget '
          'holds, or title the test with the hot path it budgets',
          line: test.line,
        ),
      );
    }
  }
  final checked = ours?.length ?? 0;
  return GateReport(
    gate: 'lint:hot-paths',
    checked:
        '$checked hot paths listed for $hotPathSdk checked, 0 exempt '
        '(${budgets.length} budget tests in ${files.length} test files)',
    findings: findings,
    notes: notes,
  );
}

/// The budget tests of one file, with the `group`s around each, read off its syntax.
final class _BudgetTests extends RecursiveAstVisitor<void> {
  _BudgetTests(
    this.source,
    this.path,
    this.declared, {
    required this.skipsLibrary,
  });

  final DartSource source;
  final String path;
  final Set<String> declared;
  final bool skipsLibrary;
  final List<BudgetTest> found = [];

  /// How many calls around the node visited switch off what they hold.
  int _switchedOff = 0;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final runner = node.target == null ? node.methodName.name : null;
    final isTest = _testRunners.contains(runner);
    final switchesOff =
        (isTest || runner == _groupRunner) && _skips(node.argumentList);
    if (isTest) _read(node, switchesOff: switchesOff);
    if (switchesOff) _switchedOff += 1;
    try {
      super.visitMethodInvocation(node);
    } finally {
      if (switchesOff) _switchedOff -= 1;
    }
  }

  void _read(MethodInvocation node, {required bool switchesOff}) {
    final positional = [
      for (final argument in node.argumentList.arguments)
        if (argument is Expression) argument,
    ];
    final title = positional.firstOrNull;
    final text = title == null ? null : _leadingText(title);
    final id = text == null ? null : budgetTitle.firstMatch(text)?.group(1);
    if (title == null || id == null) return;
    final constant = budgetConstantOf(id);
    final body = positional.elementAtOrNull(1);
    found.add((
      id: id,
      path: path,
      line: source.lineOf(node.offset),
      title: _shown(title),
      asserted: body != null && _assertsAgainst(body, constant),
      declared: declared.contains(constant),
      switchedOff: skipsLibrary || switchesOff || _switchedOff > 0,
    ));
  }

  /// The title as a finding names it: its text, an interpolation written as it stands.
  String _shown(Expression title) => switch (title) {
    SimpleStringLiteral(:final value) => value,
    AdjacentStrings(:final strings) => strings.map(_shown).join(),
    StringInterpolation(:final elements) => [
      for (final element in elements)
        switch (element) {
          InterpolationString(:final value) => value,
          _ => element.toSource(),
        },
    ].join(),
    _ => title.toSource(),
  };
}

/// Whether [arguments] carry a `skip:` that switches off what the call holds: any but `false`
/// and `null`.
bool _skips(ArgumentList arguments) => arguments.arguments.any(
  (argument) =>
      argument is NamedArgument &&
      argument.name.lexeme == 'skip' &&
      switch (argument.argumentExpression) {
        BooleanLiteral(value: false) || NullLiteral() => false,
        _ => true,
      },
);

/// The text [expression] opens with, up to its first interpolation, or `null` where it is no
/// string.
String? _leadingText(Expression expression) {
  final buffer = StringBuffer();
  bool read(Expression part) {
    switch (part) {
      case SimpleStringLiteral(:final value):
        buffer.write(value);
        return true;
      case StringInterpolation(:final elements):
        for (final element in elements) {
          if (element is! InterpolationString) return false;
          buffer.write(element.value);
        }
        return true;
      case AdjacentStrings(:final strings):
        for (final string in strings) {
          if (!read(string)) return false;
        }
        return true;
      default:
        return false;
    }
  }

  final isString = expression is StringLiteral;
  read(expression);
  return isString ? buffer.toString() : null;
}

/// Whether [body] passes [constant] to the matcher of an `expect` or `expectLater` it calls: the
/// call's second argument, at any depth within it.
bool _assertsAgainst(Expression body, String constant) {
  final visitor = _Asserts(constant);
  body.accept(visitor);
  return visitor.asserts;
}

final class _Asserts extends RecursiveAstVisitor<void> {
  _Asserts(this.constant);

  final String constant;
  bool asserts = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (asserts) return;
    if (node.target == null && _assertions.contains(node.methodName.name)) {
      final positional = [
        for (final argument in node.argumentList.arguments)
          if (argument is Expression) argument,
      ];
      if (positional.length > 1 && _mentions(positional[1], constant)) {
        asserts = true;
        return;
      }
    }
    super.visitMethodInvocation(node);
  }
}

/// Whether [node] names [constant] anywhere within it.
bool _mentions(AstNode node, String constant) {
  final visitor = _Mentions(constant);
  node.accept(visitor);
  return visitor.found;
}

final class _Mentions extends RecursiveAstVisitor<void> {
  _Mentions(this.constant);

  final String constant;
  bool found = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == constant) found = true;
  }
}
