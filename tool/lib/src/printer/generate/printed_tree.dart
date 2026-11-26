import 'dart:io';

import 'package:path/path.dart' as p;

/// What one run prints into the repository: every file's text by its path from the repository's
/// root, and the directories every file of which the printer owns.
final class PrintedTree {
  /// A tree of [files] owning [directories], both relative to the repository's root.
  PrintedTree({required Map<String, String> files, required this.directories})
    : files = {
        for (final path in files.keys.toList()..sort()) path: files[path] ?? '',
      };

  /// Every printed file's text, by its path from the repository's root, in path order.
  final Map<String, String> files;

  /// The directories the printer owns: a file under one that it does not print is stale.
  final List<String> directories;

  /// Every printed path whose bytes on disk under [root] differ from the printed ones, a missing
  /// file included, in path order.
  List<String> drifted(String root) => [
    for (final MapEntry(key: path, value: text) in files.entries)
      if (_read(p.join(root, path)) != text) path,
  ];

  /// Every file under [directories] the printer does not print, in path order.
  List<String> stale(String root) {
    final found = <String>[];
    for (final directory in directories) {
      final absolute = Directory(p.join(root, directory));
      if (!absolute.existsSync()) continue;
      for (final entity in absolute.listSync(recursive: true)) {
        if (entity is! File) continue;
        final relative = p.posix.joinAll(
          p.split(p.relative(entity.path, from: root)),
        );
        if (!files.containsKey(relative)) found.add(relative);
      }
    }
    return found..sort();
  }

  /// Writes every drifted file and deletes every stale one under [root], answering how many of
  /// each, and removes the directories that leaves empty.
  ({int written, int removed}) write(String root) {
    final drifted = this.drifted(root);
    final stale = this.stale(root);
    for (final path in drifted) {
      final file = File(p.join(root, path));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(files[path] ?? '');
    }
    for (final path in stale) {
      File(p.join(root, path)).deleteSync();
    }
    for (final directory in directories) {
      _removeEmpty(Directory(p.join(root, directory)), keep: true);
    }
    return (written: drifted.length, removed: stale.length);
  }

  static void _removeEmpty(Directory directory, {bool keep = false}) {
    if (!directory.existsSync()) return;
    for (final entity in directory.listSync()) {
      if (entity is Directory) _removeEmpty(entity);
    }
    if (!keep && directory.listSync().isEmpty) directory.deleteSync();
  }

  static String? _read(String path) {
    final file = File(path);
    return file.existsSync() ? file.readAsStringSync() : null;
  }
}
