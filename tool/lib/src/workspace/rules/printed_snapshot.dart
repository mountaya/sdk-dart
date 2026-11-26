import 'dart:io';

import 'package:path/path.dart' as p;

import 'source_files.dart';

/// The names Pigeon gives what it prints: the Dart, Swift and Kotlin sides of a channel.
const Set<String> pigeonExtensions = {'.g.dart', '.g.swift', '.g.kt'};

/// Every file Pigeon printed under [directory], keyed by its path relative to it, with its bytes
/// as text: the `*.g.dart`, `*.g.swift` and `*.g.kt` outside the build directories.
Map<String, String> pigeonOutputs(String directory) => {
  for (final file in filesUnder(directory, extensions: pigeonExtensions))
    p.posix.joinAll(p.split(p.relative(file, from: directory))): File(file)
        .readAsStringSync(),
};

/// What differs between [before] and [after], each a set of printed files keyed by path: every
/// path printed anew, no longer printed, or printed with other bytes, sorted.
List<String> printedDifferences(
  Map<String, String> before,
  Map<String, String> after,
) => [
  for (final path in {...before.keys, ...after.keys}.toList()..sort())
    if (!before.containsKey(path))
      '$path: printed anew'
    else if (!after.containsKey(path))
      '$path: no longer printed'
    else if (before[path] != after[path])
      '$path: differs from what its declaration prints',
];
