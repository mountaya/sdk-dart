import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import 'dart_source.dart';

/// What a package publishes, read from its public libraries' `export` directives without
/// resolution: each name, and the file under `lib/` that declares it.
final class PublishedNames {
  PublishedNames._(this.package, this.byFile);

  /// Follows every public library of the package at [packageDirectory], the files directly
  /// under its `lib/`, through each `export` and its `show` and `hide`, into the files that
  /// declare what is exported.
  ///
  /// A part's names are the library's, declared in the part.
  ///
  /// An export of another package is not followed: a name another package declares is that
  /// package's to publish.
  factory PublishedNames.read(String package, String packageDirectory) {
    final lib = p.join(packageDirectory, 'lib');
    final byFile = <String, Set<String>>{};
    final visited = <String>{};
    final sources = <String, DartSource>{};
    DartSource source(String path) =>
        sources.putIfAbsent(path, () => DartSource.read(path));

    void visit(String file, _Filter filter) {
      if (!File(file).existsSync()) return;
      if (!visited.add('$file\u0000${filter.key}')) return;
      final library = source(file);
      for (final unitPath in [
        file,
        for (final part in library.parts)
          p.normalize(p.join(p.dirname(file), part)),
      ]) {
        if (!File(unitPath).existsSync()) continue;
        for (final declared in topLevelNames(source(unitPath).unit)) {
          if (isPrivate(declared.name) || !filter.admits(declared.name)) {
            continue;
          }
          byFile.putIfAbsent(unitPath, () => <String>{}).add(declared.name);
        }
      }
      for (final directive
          in library.unit.directives.whereType<ExportDirective>()) {
        final next = filter.through(directive.combinators);
        for (final uri in [
          directive.uri.stringValue,
          for (final configuration in directive.configurations)
            configuration.uri.stringValue,
        ]) {
          if (uri == null) continue;
          final target = _resolve(uri, from: file, package: package, lib: lib);
          if (target != null) visit(target, next);
        }
      }
    }

    final directory = Directory(lib);
    if (directory.existsSync()) {
      final publics = [
        for (final entry in directory.listSync())
          if (entry is File && entry.path.endsWith('.dart'))
            p.normalize(entry.path),
      ]..sort();
      for (final library in publics) {
        visit(library, const _Filter.all());
      }
    }
    return PublishedNames._(package, byFile);
  }

  /// The package's name.
  final String package;

  /// Each file under `lib/` that declares a published name, absolute, with the names it
  /// publishes.
  final Map<String, Set<String>> byFile;

  /// Every published name.
  Set<String> get names => {for (final names in byFile.values) ...names};

  /// Whether [name], declared in [file], is published.
  bool publishes(String file, String name) =>
      byFile[p.normalize(file)]?.contains(name) ?? false;

  /// The published names declared in files under [directory], absolute.
  Set<String> declaredUnder(String directory) => {
    for (final entry in byFile.entries)
      if (p.isWithin(directory, entry.key)) ...entry.value,
  };
}

/// The names an export chain lets through: every name but a hidden set, or a shown set alone.
final class _Filter {
  const _Filter.all() : shown = null, hidden = const {};

  const _Filter._(this.shown, this.hidden);

  final Set<String>? shown;
  final Set<String> hidden;

  bool admits(String name) =>
      !hidden.contains(name) && (shown?.contains(name) ?? true);

  _Filter through(NodeList<Combinator> combinators) {
    var filter = this;
    for (final combinator in combinators) {
      if (combinator is ShowCombinator) {
        final names = {for (final name in combinator.shownNames) name.name};
        filter = _Filter._({
          for (final name in names)
            if (filter.admits(name)) name,
        }, const {});
      } else if (combinator is HideCombinator) {
        final names = {for (final name in combinator.hiddenNames) name.name};
        filter = _Filter._(filter.shown, {...filter.hidden, ...names});
      }
    }
    return filter;
  }

  String get key {
    final shownKey = switch (shown) {
      null => '*',
      final names => (names.toList()..sort()).join(','),
    };
    return '$shownKey|${(hidden.toList()..sort()).join(',')}';
  }
}

String? _resolve(
  String uri, {
  required String from,
  required String package,
  required String lib,
}) {
  if (uri.startsWith('dart:')) return null;
  if (uri.startsWith('package:')) {
    final prefix = 'package:$package/';
    if (!uri.startsWith(prefix)) return null;
    return p.normalize(p.join(lib, uri.substring(prefix.length)));
  }
  return p.normalize(p.join(p.dirname(from), uri));
}
