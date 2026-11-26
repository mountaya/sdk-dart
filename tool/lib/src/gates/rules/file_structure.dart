import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import '../contracts/gate_report.dart';
import 'dart_source.dart';
import 'names.dart';

/// The kinds each package may use (SPEC.md section 6).
///
/// The set is closed.
const Map<String, Set<String>> packageKinds = {
  'mountaya_client': {'contracts', 'engines', 'rules', 'testing'},
  'mountaya_admin': {'contracts', 'engines', 'rules'},
  'mountaya_geo': {'contracts', 'engines', 'rules', 'testing'},
  'mountaya_navigation_flutter': {'contracts', 'engines'},
  'mountaya_elements_flutter': {
    'contracts',
    'engines',
    'rules',
    'widgets',
    'testing',
  },
};

/// Every kind any package uses.
const Set<String> allKinds = {
  'contracts',
  'engines',
  'rules',
  'testing',
  'widgets',
};

/// Topic directories under `lib/src/` the law does not read: the printer's and Pigeon's.
const Set<String> printedTopics = {'generated', 'pigeon'};

/// Directories directly under a package's `test/` whose tests read a whole surface rather than
/// one library, and which mirror no path: the contract's runners and the tests of the printed
/// surface as a whole.
const Set<String> unmirroredTests = {'conformance', 'generated'};

/// Applies the layout law of SPEC.md section 6 to every published package of [workspace].
GateReport checkFileStructure(Workspace workspace) {
  final findings = <Finding>[];
  var checked = 0;
  final packages = workspace.packages.toList();
  for (final member in packages) {
    final result = _checkPackage(workspace, member);
    findings.addAll(result.findings);
    checked += result.checked;
  }
  return GateReport(
    gate: 'lint:structure',
    checked:
        '$checked files checked in ${packages.length} packages '
        '(${packages.map((member) => member.name).join(', ')})',
    findings: findings,
  );
}

({List<Finding> findings, int checked}) _checkPackage(
  Workspace workspace,
  WorkspaceMember member,
) {
  final findings = <Finding>[];
  var checked = 0;
  void find(String absolute, String message, {int? line}) =>
      findings.add(Finding(workspace.relative(absolute), message, line: line));

  final kinds = packageKinds[member.name];
  if (kinds == null) {
    find(
      member.directory,
      'the kinds table names no `${member.name}`: a package states which kinds it uses '
      '(SPEC.md section 6)',
    );
    return (findings: findings, checked: 0);
  }

  final lib = member.resolve('lib');
  final src = p.join(lib, 'src');
  final libraryFiles = <String>{};

  // The public libraries: the files directly under lib/, and nothing else outside lib/src/.
  final publicLibraries = <String>[];
  if (Directory(lib).existsSync()) {
    for (final entry in _sorted(Directory(lib).listSync())) {
      final name = p.basename(entry.path);
      if (entry is Directory && name != 'src') {
        find(
          entry.path,
          'a public library sits directly under lib/, and everything else under lib/src/',
        );
      } else if (entry is File && name.endsWith('.dart')) {
        publicLibraries.add(p.normalize(entry.path));
      }
    }
  }

  // What a public library's conditional export reaches beside a topic's own library: the stub
  // and the real library of a compile-time barrier (SPEC.md section 4).
  final conditionalTargets = <String>{};
  for (final library in publicLibraries) {
    checked += 1;
    final source = DartSource.read(library);
    for (final directive
        in source.unit.directives.whereType<ExportDirective>()) {
      if (directive.configurations.isEmpty) continue;
      for (final uri in [
        directive.uri.stringValue,
        for (final configuration in directive.configurations)
          configuration.uri.stringValue,
      ]) {
        if (uri != null && !uri.contains(':')) {
          conditionalTargets.add(p.normalize(p.join(lib, uri)));
        }
      }
    }
    if (p.basenameWithoutExtension(library) == member.name) {
      findings.addAll(_checkBarrel(workspace, source, lib, conditionalTargets));
    }
  }

  if (Directory(src).existsSync()) {
    for (final entry in _sorted(Directory(src).listSync())) {
      final name = p.basename(entry.path);
      final relative = workspace.relative(entry.path);
      if (entry is File) {
        if (isPrinted(relative, root: workspace.root)) continue;
        if (name.endsWith('.dart')) {
          find(
            entry.path,
            'a file directly under lib/src/: it belongs under a topic, `lib/src/<topic>/<kind>/`',
          );
        }
        continue;
      }
      if (entry is! Directory || printedTopics.contains(name)) continue;
      if (allKinds.contains(name)) {
        find(
          entry.path,
          '`$name` is a kind, and a kind sits under a topic: `lib/src/<topic>/$name/`',
        );
        continue;
      }
      if (!isSnakeCase(name)) {
        find(entry.path, 'a topic is named in snake_case');
      }
      final topicResult = _checkTopic(
        workspace,
        member,
        entry,
        kinds,
        conditionalTargets,
      );
      findings.addAll(topicResult.findings);
      checked += topicResult.checked;
      libraryFiles.addAll(topicResult.files);
    }
  }

  findings.addAll(_checkTests(workspace, member, publicLibraries));
  for (final directory in [lib, member.resolve('test')]) {
    for (final empty in _emptyDirectories(directory)) {
      find(empty, 'an empty directory');
    }
  }
  return (findings: findings, checked: checked);
}

/// The barrel exports each topic's own library and nothing else, so two topics never edit one file
/// (SPEC.md section 6).
///
/// A conditional export's clauses are the one exception.
List<Finding> _checkBarrel(
  Workspace workspace,
  DartSource barrel,
  String lib,
  Set<String> conditionalTargets,
) {
  final findings = <Finding>[];
  for (final directive in barrel.unit.directives.whereType<ExportDirective>()) {
    final uri = directive.uri.stringValue;
    if (uri == null ||
        uri.contains(':') ||
        directive.configurations.isNotEmpty) {
      continue;
    }
    final target = p.normalize(p.join(lib, uri));
    final segments = p.split(p.relative(target, from: lib));
    final isTopicLibrary =
        segments.length == 3 &&
        segments[0] == 'src' &&
        segments[2] == '${segments[1]}.dart';
    if (!isTopicLibrary) {
      findings.add(
        Finding(
          workspace.relative(barrel.path),
          'the barrel exports `$uri`, which is not a topic\'s own library: it exports '
          '`src/<topic>/<topic>.dart` and nothing else',
          line: barrel.lineOf(directive.offset),
        ),
      );
    }
  }
  return findings;
}

({List<Finding> findings, int checked, Set<String> files}) _checkTopic(
  Workspace workspace,
  WorkspaceMember member,
  Directory topic,
  Set<String> kinds,
  Set<String> conditionalTargets,
) {
  final findings = <Finding>[];
  final files = <String>{};
  var checked = 0;
  void find(String absolute, String message, {int? line}) =>
      findings.add(Finding(workspace.relative(absolute), message, line: line));
  final topicName = p.basename(topic.path);
  final ownLibrary = p.join(topic.path, '$topicName.dart');
  var holdsKinds = false;

  for (final entry in _sorted(topic.listSync())) {
    final name = p.basename(entry.path);
    if (entry is File) {
      final path = p.normalize(entry.path);
      if (!name.endsWith('.dart') ||
          isPrinted(workspace.relative(path), root: workspace.root)) {
        continue;
      }
      if (path == ownLibrary) {
        checked += 1;
        findings.addAll(
          _checkTopicLibrary(
            workspace,
            DartSource.read(path),
            topic.path,
            acrossTopics: conditionalTargets.contains(path),
          ),
        );
      } else if (conditionalTargets.contains(path)) {
        checked += 1;
      } else {
        find(
          path,
          'a file under a topic sits in a kind directory, or is the topic\'s own library '
          '`$topicName.dart`',
        );
      }
      continue;
    }
    if (entry is! Directory) continue;
    // A directory Pigeon or the printer fills, such as a seam's channel, is outside the law.
    final printed = filesUnder(entry.path);
    if (printed.isNotEmpty &&
        printed.every(
          (file) => isPrinted(workspace.relative(file), root: workspace.root),
        )) {
      continue;
    }
    if (!allKinds.contains(name)) {
      find(
        entry.path,
        '`$name` is not a kind: ${(kinds.toList()..sort()).join(', ')}',
      );
      continue;
    }
    if (!kinds.contains(name)) {
      find(
        entry.path,
        '`$name` is not a kind ${member.name} uses: ${(kinds.toList()..sort()).join(', ')}',
      );
      continue;
    }
    for (final inner in _sorted(entry.listSync())) {
      final innerName = p.basename(inner.path);
      if (inner is Directory) {
        find(inner.path, 'nothing nests below `<topic>/<kind>/`');
        continue;
      }
      if (inner is! File || !innerName.endsWith('.dart')) continue;
      final path = p.normalize(inner.path);
      if (isPrinted(workspace.relative(path), root: workspace.root)) continue;
      holdsKinds = true;
      checked += 1;
      files.add(path);
      findings.addAll(
        _checkKindFile(workspace, DartSource.read(path), topicName),
      );
    }
  }
  if (holdsKinds && !File(ownLibrary).existsSync()) {
    find(
      topic.path,
      'the topic has no library of its own, `$topicName.dart` beside its kinds, exporting '
      'its published names with `show`',
    );
  }
  return (findings: findings, checked: checked, files: files);
}

/// A topic's own library declares nothing, and exports files of its own topic, each with `show`.
///
/// One that a public library's conditional export reaches gathers a compile-time barrier's names
/// from the topics that declare them, so it may export across topics ([acrossTopics]).
List<Finding> _checkTopicLibrary(
  Workspace workspace,
  DartSource library,
  String topic, {
  bool acrossTopics = false,
}) {
  final findings = <Finding>[];
  final path = workspace.relative(library.path);
  for (final declared in topLevelNames(library.unit)) {
    findings.add(
      Finding(
        path,
        'a topic\'s own library declares nothing: `${declared.name}` belongs in a kind directory',
        line: library.lineOf(declared.node.offset),
      ),
    );
  }
  for (final directive
      in library.unit.directives.whereType<ExportDirective>()) {
    final uri = directive.uri.stringValue;
    final line = library.lineOf(directive.offset);
    if (uri == null) continue;
    final outside = !p.isWithin(topic, p.normalize(p.join(topic, uri)));
    if (uri.contains(':') || (outside && !acrossTopics)) {
      findings.add(
        Finding(
          path,
          'a topic\'s library exports its own topic\'s files alone, not `$uri`',
          line: line,
        ),
      );
      continue;
    }
    if (!directive.combinators.any(
      (combinator) => combinator is ShowCombinator,
    )) {
      findings.add(
        Finding(
          path,
          'exports `$uri` without `show`: every published name is written down where the topic is',
          line: line,
        ),
      );
    }
  }
  return findings;
}

/// A file under a kind is named in snake_case after its primary declaration, and holds `part`
/// directives only where it is a closed family's library.
List<Finding> _checkKindFile(
  Workspace workspace,
  DartSource source,
  String topicName,
) {
  final findings = <Finding>[];
  final path = workspace.relative(source.path);
  final stem = p.basenameWithoutExtension(source.path);
  if (!isSnakeCase(stem)) {
    findings.add(
      Finding(
        path,
        'a file is named in snake_case after its primary declaration',
      ),
    );
  }
  final declared = [for (final entry in topLevelNames(source.unit)) entry.name];
  final family = closedFamilyRoots(source.unit);
  findings.addAll(_checkParts(workspace, source, family));
  final namedAfterTopic =
      family.isNotEmpty &&
      source.unit.directives.any((directive) => directive is PartDirective) &&
      stem == topicName;
  if (!namedAfterTopic && !declared.any((name) => namesFile(stem, name))) {
    findings.add(
      Finding(
        path,
        declared.isEmpty
            ? 'the file declares nothing, so it is named after nothing'
            : 'the file is named after none of its declarations '
                  '(${declared.take(4).join(', ')}${declared.length > 4 ? ', …' : ''}): '
                  'name it `${snakeCase(declared.first.replaceFirst(RegExp('^_+'), ''))}.dart`',
      ),
    );
  }
  return findings;
}

/// The closed families [unit] roots: each class it declares itself that is `sealed`, or `abstract`
/// and `final`, the two modifiers that hold a hierarchy within one library (SPEC.md section 6).
Set<String> closedFamilyRoots(CompilationUnit unit) => {
  for (final declaration in unit.declarations.whereType<ClassDeclaration>())
    if (declaration.sealedKeyword != null ||
        (declaration.abstractKeyword != null &&
            declaration.finalKeyword != null))
      declaration.namePart.typeName.lexeme,
};

/// A library holds `part` directives only where its own declaration roots a closed family,
/// `sealed` or `abstract final`, and where each part declares a member of that family: a class
/// that extends, implements or mixes in one of [roots], or a member of one, within the library
/// (SPEC.md section 6).
List<Finding> _checkParts(
  Workspace workspace,
  DartSource library,
  Set<String> roots,
) {
  final directives = library.unit.directives
      .whereType<PartDirective>()
      .toList();
  if (directives.isEmpty) return const [];
  final path = workspace.relative(library.path);
  if (roots.isEmpty) {
    return [
      Finding(
        path,
        '`part` is for a closed family alone, a library whose own declaration is `sealed` or '
        '`abstract final`, and this library declares neither',
        line: library.lineOf(directives.first.offset),
      ),
    ];
  }
  final parts = [
    for (final directive in directives)
      (
        directive: directive,
        uri: directive.uri.stringValue ?? '',
        source: _partSource(library, directive.uri.stringValue),
      ),
  ];
  final supertypes = <String, Set<String>>{
    for (final unit in [
      library.unit,
      for (final part in parts) ?part.source?.unit,
    ])
      for (final declaration in unit.declarations)
        ?_typeName(declaration): _supertypes(declaration),
  };
  final members = {...roots};
  for (var grew = true; grew;) {
    grew = false;
    for (final MapEntry(key: name, value: named) in supertypes.entries) {
      if (!members.contains(name) && named.any(members.contains)) {
        members.add(name);
        grew = true;
      }
    }
  }
  final family = (roots.toList()..sort()).map((root) => '`$root`').join(', ');
  final findings = <Finding>[];
  for (final (:directive, :uri, :source) in parts) {
    final line = library.lineOf(directive.offset);
    if (source == null) {
      findings.add(
        Finding(
          path,
          "`part '$uri'` names no file beside the library",
          line: line,
        ),
      );
      continue;
    }
    final declaresMember = source.unit.declarations.any(
      (declaration) => switch (_typeName(declaration)) {
        final name? => members.contains(name) && !roots.contains(name),
        null => false,
      },
    );
    if (!declaresMember) {
      findings.add(
        Finding(
          path,
          "`part '$uri'` declares no member of $family: a closed family's parts each declare "
          'one of its members',
          line: line,
        ),
      );
    }
  }
  return findings;
}

/// The part [uri] of [library] names, parsed, or `null` where it names no file beside it.
DartSource? _partSource(DartSource library, String? uri) {
  if (uri == null || uri.contains(':')) return null;
  final file = File(p.normalize(p.join(p.dirname(library.path), uri)));
  return file.existsSync() ? DartSource.read(file.path) : null;
}

/// The name of the class or mixin [declaration] declares, or `null` for any other declaration.
String? _typeName(CompilationUnitMember declaration) => switch (declaration) {
  ClassDeclaration() || MixinDeclaration() => declaredName(declaration),
  _ => null,
};

/// The types [declaration] names as its supertypes: the class it extends, the ones it implements
/// and mixes in, and a mixin's constraints.
Set<String> _supertypes(CompilationUnitMember declaration) =>
    switch (declaration) {
      ClassDeclaration(:final extendsClause, :final implementsClause) => {
        ?extendsClause?.superclass.name.lexeme,
        ...?implementsClause?.interfaces.map((type) => type.name.lexeme),
        ...?declaration.withClause?.mixinTypes.map((type) => type.name.lexeme),
      },
      MixinDeclaration(:final onClause, :final implementsClause) => {
        ...?onClause?.superclassConstraints.map((type) => type.name.lexeme),
        ...?implementsClause?.interfaces.map((type) => type.name.lexeme),
      },
      _ => const {},
    };

/// Every test outside `test/conformance/` and `test/generated/` sits at the path its library
/// mirrors: `lib/src/camera/rules/fit.dart` is tested by `test/camera/rules/fit_test.dart`.
///
/// The contract's runners and the tests of the printed surface as a whole mirror no library.
List<Finding> _checkTests(
  Workspace workspace,
  WorkspaceMember member,
  List<String> publicLibraries,
) {
  final findings = <Finding>[];
  final test = member.resolve('test');
  for (final file in filesUnder(test)) {
    final relative = p.posix.joinAll(p.split(p.relative(file, from: test)));
    if (unmirroredTests.contains(p.posix.split(relative).first)) continue;
    if (p.basename(file) == 'flutter_test_config.dart') continue;
    final path = workspace.relative(file);
    if (!relative.endsWith('_test.dart')) {
      findings.add(
        Finding(
          path,
          'a file under test/ is a test named `<file>_test.dart` at its library\'s mirrored path, '
          'or sits under test/conformance/ or test/generated/',
        ),
      );
      continue;
    }
    final mirrored = relative.substring(
      0,
      relative.length - '_test.dart'.length,
    );
    final candidates = [
      member.resolve(p.join('lib', 'src', '$mirrored.dart')),
      if (!mirrored.contains('/'))
        member.resolve(p.join('lib', '$mirrored.dart')),
    ];
    if (!candidates.any((candidate) => File(candidate).existsSync())) {
      findings.add(
        Finding(
          path,
          'no library at the mirrored path `${workspace.relative(candidates.first)}`',
        ),
      );
    }
  }
  return findings;
}

List<String> _emptyDirectories(String directory) {
  final root = Directory(directory);
  if (!root.existsSync()) return const [];
  final empty = <String>[];
  bool holdsFiles(Directory current) {
    var holds = false;
    for (final entry in _sorted(current.listSync())) {
      if (entry is File) {
        holds = true;
      } else if (entry is Directory) {
        final name = p.basename(entry.path);
        final isPrintedTopic =
            printedTopics.contains(name) && p.basename(current.path) == 'src';
        if (skippedDirectories.contains(name) || isPrintedTopic) {
          holds = true;
          continue;
        }
        if (holdsFiles(entry)) {
          holds = true;
        } else {
          empty.add(p.normalize(entry.path));
        }
      }
    }
    return holds;
  }

  holdsFiles(root);
  return empty..sort();
}

List<FileSystemEntity> _sorted(List<FileSystemEntity> entries) =>
    entries..sort((a, b) => a.path.compareTo(b.path));
