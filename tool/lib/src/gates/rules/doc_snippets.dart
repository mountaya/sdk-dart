import 'package:path/path.dart' as p;

import '../contracts/gate_report.dart';
import 'readme_snippets.dart';
import 'skill_snippets.dart';

/// A top-level declaration no function body can hold, at the start of a line: a class, a mixin,
/// an enum, an extension, an extension type or a typedef, with any modifier before it, or a
/// program's `main`.
final RegExp _libraryDeclaration = RegExp(
  r'^(?:(?:abstract|base|final|interface|sealed|mixin)\s+)*'
  r'(?:class|mixin|enum|extension|typedef)\b'
  r'|^(?:void|Future<void>)\s+main\s*\(',
);

/// An import of a library a consumer declares among its dev dependencies alone: a test runner's
/// or the fake clock's.
final RegExp _testImport = RegExp(
  r'''^import\s+['"]package:(?:test|flutter_test|fake_async)/''',
);

/// A statement at the start of a line, which no library may hold at its top level: an `await`,
/// a statement opened by its keyword, or an expression statement, a call, a cascade, an
/// assignment, an increment or the bare read of a name or a member.
final RegExp _statement = RegExp(
  r'^(?:await\b|if\s*\(|for\s*\(|while\s*\(|do\b|try\b|switch\s*\(|return\b|throw\b'
  r'|[A-Za-z_$][\w$]*(?:\??\.[A-Za-z_$][\w$]*|\[[^\]]*\])*'
  r'\s*(?:\(|\?*\.\.|(?:[-+*/%&|^~]|\?\?)?=(?![=>])|\+\+|--|;))',
);

/// A line that is neither code nor a statement: a blank line, a comment, or a directive.
final RegExp _notCode = RegExp(
  r'^(?:\s|$|//|/\*|\*|import\b|export\b|library\b|part\b)',
);

/// Whether [fence] is a library of its own, printed as a file, as written, rather than as the
/// statements of a function: it declares at its top level what no function body can, a class or
/// a program's `main` among it; or it holds declarations alone, top-level functions and
/// variables, no line of it opening a statement or awaiting, which a function body would hold as
/// locals its analyzer reads as never used.
bool isLibraryFence(Fence fence) {
  if (fence.code.any(_libraryDeclaration.hasMatch)) return true;
  final top = [
    for (final line in fence.code)
      if (!_notCode.hasMatch(line)) line,
  ];
  return top.isNotEmpty &&
      !top.any(
        (line) =>
            _statement.hasMatch(line) || RegExp(r'\bawait\b').hasMatch(line),
      );
}

/// Whether [fence] is a test: it imports `package:test`, `package:flutter_test` or
/// `package:fake_async`, which a consumer declares among its dev dependencies alone, so it is
/// printed under the consumer's `test/`, where a dev dependency may be imported.
bool isTestFence(Fence fence) =>
    fence.code.any((line) => _testImport.hasMatch(line.trim()));

/// The path, inside a consumer, that [fence] is printed at, the library fence [index] of its
/// consumer counted from 1: `lib/doc_snippet_<index>.dart`, or `test/doc_snippet_<index>_test.dart`
/// for a test.
String fenceFilePath(Fence fence, int index) => isTestFence(fence)
    ? 'test/doc_snippet_${index}_test.dart'
    : 'lib/doc_snippet_$index.dart';

/// The path, inside a consumer, that the statement fences are printed at together: the
/// `lib/doc_snippets.dart` library, or `test/doc_snippets_test.dart` for [tests].
String statementsPath({required bool tests}) =>
    tests ? 'test/doc_snippets_test.dart' : 'lib/doc_snippets.dart';

/// The comment lines the file of a library [fence] opens on, which [fenceFileFindings] counts.
List<String> fenceFileHeader(Fence fence) => [
  '// Printed from ${fence.document}, line ${fence.line}, by tool/doc_snippets.dart,',
  '// for the analyzer alone: never committed, and written again by every run.',
];

/// The file a library [fence] is printed as: [fenceFileHeader], then the fence's lines as
/// written, so each line of the file stands a fixed distance from its line in the document.
String printFenceFile(Fence fence) =>
    [...fenceFileHeader(fence), ...fence.code, ''].join('\n');

/// The library the statement [fences] of the documents are printed as, each a function of its
/// own, as the README's are ([printSnippetLibrary]).
String printDocSnippets(List<Fence> fences) => printSnippetLibrary(
  fences,
  header: [
    'Printed from the documents named on the command line by tool/doc_snippets.dart,',
    'for the analyzer alone: never committed, and written again by every run.',
  ],
  documents: 'the documents named on the command line',
  className: 'DocSnippets',
);

/// The lines of [output], `dart analyze --format=machine`'s, by the file each issue names,
/// written as its last two path segments, `lib/doc_snippet_3.dart`, which name a file inside a
/// consumer whichever way the analyzer spells the directory above it; a line stating no issue
/// is left out.
Map<String, List<String>> analyzerLinesByFile(String output) {
  final byFile = <String, List<String>>{};
  for (final line in output.split('\n')) {
    final issue = analyzerIssue(line);
    if (issue == null) continue;
    final segments = p.split(p.normalize(issue.file));
    final key = p.posix.joinAll(
      segments.skip(segments.length > 2 ? segments.length - 2 : 0),
    );
    byFile.putIfAbsent(key, () => []).add(line);
  }
  return byFile;
}

/// Each issue of [lines], `dart analyze --format=machine`'s about the file a library [fence] is
/// printed as, as a finding at the line of the document the issue stands on, read past
/// [fenceFileHeader], or at the line the fence opens on where the issue stands outside its code.
List<Finding> fenceFileFindings(Iterable<String> lines, Fence fence) {
  final header = fenceFileHeader(fence).length;
  return [
    for (final line in lines)
      if (analyzerIssue(line) case final issue?)
        Finding(
          fence.document,
          '${issue.severity} ${issue.code} in the snippet opening on line ${fence.line}: '
          '${issue.message}',
          line: switch (issue.line - header) {
            final at when at >= 1 && at <= fence.code.length => fence.line + at,
            _ => fence.line,
          },
        ),
  ];
}
