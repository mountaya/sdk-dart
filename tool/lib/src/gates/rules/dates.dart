import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';

/// The one file that writes a date for a reader, keyed by its path relative to the repository's
/// root and valued by the sentence that makes it the home (SPEC.md section 7).
const Map<String, String> dateHomes = {
  'packages/mountaya_geo/lib/src/format/rules/locale_date_text.dart':
      'The one home of every date Geo writes for a reader: it builds each `DateFormat` from the '
      'locale\'s own pattern and sets a French one in French typography, `1er` and no-break '
      'spaces (`geo.format.locale-services`), and `formatDateTime`, the readout card and the '
      'time slider\'s moment all write through it.',
};

/// The names that write a date for a reader, each with what it is.
const Map<String, String> dateWriters = {
  'DateFormat':
      '`package:intl`\'s formatter, which writes a date in no language\'s typography: "1 janv." '
      'where a French reader reads "1er janv."',
};

/// The calls that write a date for a reader, each with what it writes: Flutter's localizations'
/// own, which set no language's typography either.
const Map<String, String> dateWritingCalls = {
  'formatCompactDate': 'Flutter\'s localizations\' compact date',
  'formatFullDate': 'Flutter\'s localizations\' full date',
  'formatMediumDate': 'Flutter\'s localizations\' medium date',
  'formatMonthYear': 'Flutter\'s localizations\' month and year',
  'formatShortDate': 'Flutter\'s localizations\' short date',
  'formatShortMonthDay': 'Flutter\'s localizations\' day and month',
  'formatTimeOfDay': 'Flutter\'s localizations\' time of day',
  'formatYear': 'Flutter\'s localizations\' year',
};

/// The directories of an example or a consumer whose Dart is code that ships: its libraries
/// and its executables, never its tests, which build the date they expect as they like.
const List<String> _shippedDirectories = ['bin', 'lib'];

/// Every hand-written file that writes for a reader: each published package's libraries, and the
/// libraries and executables of every example and consumer, Trail and its session server among
/// them. A printed file is its printer's to write.
List<String> dateScopeFiles(Workspace workspace) => [
  for (final member in workspace.packages) ...libraryFiles(workspace, member),
  for (final package in consumerDirectories(workspace))
    for (final directory in _shippedDirectories)
      for (final file in filesUnder(p.join(package, directory)))
        if (!isPrinted(workspace.relative(file), root: workspace.root)) file,
];

/// Every date [workspace] writes for a reader outside the one home, [dateHomes]: a `DateFormat`
/// named, or one of Flutter's localizations' date writers called (SPEC.md section 7). Each home
/// is held to still naming `DateFormat`, so an entry that excuses nothing is refused too.
List<Finding> dateFindings(
  Workspace workspace, {
  Map<String, String> homes = dateHomes,
}) {
  final findings = <Finding>[];
  final writing = <String>{};
  for (final file in dateScopeFiles(workspace)) {
    final path = workspace.relative(file);
    final found = dateSourceFindings(DartSource.read(file), path);
    if (found.isNotEmpty) writing.add(path);
    if (!homes.containsKey(path)) findings.addAll(found);
  }
  for (final home in homes.keys) {
    if (!writing.contains(home)) {
      findings.add(
        Finding(
          home,
          'is named the home of every date, and writes none: move the home, or drop its entry',
        ),
      );
    }
  }
  return findings;
}

/// What [source], printed as [path], writes of a date for a reader: each line that names a
/// [dateWriters] name or calls a [dateWritingCalls] method, once.
List<Finding> dateSourceFindings(DartSource source, String path) {
  final visitor = _DateScan(source, path);
  source.unit.accept(visitor);
  return visitor.findings;
}

final class _DateScan extends RecursiveAstVisitor<void> {
  _DateScan(this.source, this.path);

  final DartSource source;
  final String path;
  final List<Finding> findings = [];
  final Set<int> _lines = {};

  void _find(AstNode node, String message) {
    final line = source.lineOf(node.offset);
    if (_lines.add(line)) findings.add(Finding(path, message, line: line));
  }

  void _named(AstNode node, String name) {
    if (dateWriters[name] case final what?) {
      _find(
        node,
        'names `$name`, $what: a date is written through `formatDateTime`, whose one home sets '
        'each language\'s typography',
      );
    }
  }

  @override
  void visitNamedType(NamedType node) {
    _named(node, node.name.lexeme);
    super.visitNamedType(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    _named(node, node.name);
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (dateWritingCalls[name] case final what?) {
      _find(
        node,
        'calls `$name`, $what, in no language\'s typography: a date is written through '
        '`formatDateTime`',
      );
    }
    super.visitMethodInvocation(node);
  }
}
