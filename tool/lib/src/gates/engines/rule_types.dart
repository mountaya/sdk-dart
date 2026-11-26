import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:path/path.dart' as p;

import '../../workspace/contracts/workspace.dart';
import '../../workspace/rules/source_files.dart';
import 'workspace_analysis.dart';

/// Whether [uri] is a library whose types make a rule a Flutter package's own: Flutter's, the
/// engine's `dart:ui`, or MapLibre's.
bool isRendererLibrary(Uri uri) =>
    (uri.scheme == 'package' &&
        (uri.pathSegments.firstOrNull == 'flutter' ||
            uri.pathSegments.firstOrNull == 'maplibre_gl')) ||
    uri.toString() == 'dart:ui';

/// The files under a `rules/` directory of a Flutter member of [workspace], each with whether
/// any identifier it writes resolves into Flutter, `dart:ui` or `maplibre_gl` (SPEC.md section
/// 7).
///
/// Returns `null` where the analyzer cannot resolve the members, such as before `flutter pub
/// get` has run.
Future<Map<String, bool>?> rendererTypedRules(Workspace workspace) async {
  final flutterMembers = [
    for (final member in workspace.packages)
      if (member.usesFlutter) member,
  ];
  final files = [
    for (final member in flutterMembers)
      for (final file in libraryFiles(workspace, member))
        if (p.split(file).contains('rules')) file,
  ];
  if (files.isEmpty) return const {};
  final analysis = WorkspaceAnalysis.open([
    for (final member in flutterMembers) member.directory,
  ]);
  try {
    final typed = <String, bool>{};
    for (final file in files) {
      final result = await analysis.resolvedUnit(file);
      if (result == null) return null;
      final visitor = _RendererNames();
      result.unit.accept(visitor);
      typed[file] = visitor.found;
    }
    return typed;
  } finally {
    await analysis.close();
  }
}

final class _RendererNames extends RecursiveAstVisitor<void> {
  bool found = false;

  void _read(Element? element) {
    final library = element?.library;
    if (library != null && isRendererLibrary(library.uri)) found = true;
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    _read(node.element);
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitNamedType(NamedType node) {
    _read(node.element);
    super.visitNamedType(node);
  }
}

/// The resolved unit of a file, through [WorkspaceAnalysis].
extension ResolvedUnits on WorkspaceAnalysis {
  /// The file at [path] resolved, or `null` where it does not resolve.
  Future<ResolvedUnitResult?> resolvedUnit(String path) async {
    final result = await sessionFor(path).getResolvedUnit(p.normalize(path));
    return result is ResolvedUnitResult ? result : null;
  }
}
