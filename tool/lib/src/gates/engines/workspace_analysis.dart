import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:path/path.dart' as p;

/// The analyzer over a set of package directories, resolved against the package configuration
/// pub wrote for them, for the gates that need what a name resolves to.
final class WorkspaceAnalysis {
  WorkspaceAnalysis._(this._collection);

  /// Opens the analyzer over [directories], each absolute.
  factory WorkspaceAnalysis.open(List<String> directories) =>
      WorkspaceAnalysis._(
        AnalysisContextCollection(
          includedPaths: [
            for (final directory in directories) p.normalize(directory),
          ],
        ),
      );

  final AnalysisContextCollection _collection;

  /// The session that analyses the file or directory at [path].
  AnalysisSession sessionFor(String path) =>
      _collection.contextFor(p.normalize(path)).currentSession;

  /// The library at [uri] as the context analysing [directory] resolves it, or `null` where it
  /// does not resolve there: a package the directory's resolution does not reach.
  Future<LibraryElement?> library(String directory, String uri) async {
    final context = _collection.contextFor(p.normalize(directory));
    final result = await context.currentSession.getLibraryByUri(uri);
    return result is LibraryElementResult ? result.element : null;
  }

  /// The names the library at [uri] exports, as the context of [directory] resolves it; empty
  /// where it does not resolve.
  Future<Set<String>> exportedNames(String directory, String uri) async {
    final element = await library(directory, uri);
    if (element == null) return const {};
    return element.exportNamespace.definedNames2.keys.toSet();
  }

  /// Releases the analyzer.
  Future<void> close() => _collection.dispose();
}
