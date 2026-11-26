/// One Dart fence of a Markdown document.
final class Fence {
  /// A fence opening on [line] of [document], holding [code].
  const Fence(this.document, this.line, this.code, {this.skipped});

  /// The document, relative to the repository's root.
  final String document;

  /// The line the fence opens on, counted from 1.
  final int line;

  /// The fence's lines, as written.
  final List<String> code;

  /// The reason its `<!-- dart:skip <reason> -->` marker names, or `null` where it compiles.
  final String? skipped;

  /// Whether the snippet needs Flutter: it imports Flutter, MapLibre or a Flutter package here,
  /// so the Flutter consumer compiles it and the pure one cannot.
  bool get needsFlutter => code.any(
    (line) => RegExp(
      r'''^import\s+['"](package:flutter/|dart:ui|package:maplibre_gl/|package:mountaya_elements_flutter/|package:mountaya_navigation_flutter/)''',
    ).hasMatch(line.trim()),
  );
}

/// The marker that opts the fence below it out of the compile, with its reason.
const String skipMarker = '<!-- dart:skip';

/// Reads every fence tagged `dart` in [markdown], in order.
///
/// Throws a [FormatException] for a fence never closed, and for a skip marker that names no
/// reason, does not end on its own line, or stands above no Dart fence.
List<Fence> dartFences(String document, String markdown) {
  final lines = [for (final line in markdown.split('\n')) line.trimRight()];
  final fences = <Fence>[];
  ({int line, String reason})? marker;
  var index = 0;
  while (index < lines.length) {
    final line = lines[index];
    if (line.startsWith(skipMarker)) {
      if (!line.endsWith('-->')) {
        throw FormatException(
          '$document:${index + 1}: a skip marker ends on its own line',
        );
      }
      final reason = line.substring(skipMarker.length, line.length - 3).trim();
      if (reason.isEmpty) {
        throw FormatException(
          '$document:${index + 1}: a skip marker names the reason it skips',
        );
      }
      marker = (line: index + 1, reason: reason);
      index += 1;
      continue;
    }
    if (!line.startsWith('```')) {
      if (marker != null && line.isNotEmpty) {
        throw FormatException(
          '$document:${marker.line}: a skip marker stands above no fence',
        );
      }
      index += 1;
      continue;
    }
    final language = line.substring(3).trim();
    final opening = index;
    final code = <String>[];
    index += 1;
    while (index < lines.length && lines[index] != '```') {
      code.add(lines[index]);
      index += 1;
    }
    if (index >= lines.length) {
      throw FormatException(
        '$document:${opening + 1}: a fence that is never closed',
      );
    }
    index += 1;
    if (language == 'dart') {
      fences.add(Fence(document, opening + 1, code, skipped: marker?.reason));
    } else if (marker != null) {
      throw FormatException(
        '$document:${marker.line}: a skip marker stands above no Dart fence',
      );
    }
    marker = null;
  }
  if (marker != null) {
    throw FormatException(
      '$document:${marker.line}: a skip marker stands above no fence',
    );
  }
  return fences;
}

/// Prints the Dart library a consumer compiles [fences] as: each compiled snippet in a function
/// of its own, since a snippet is written as the statements a consumer pastes, its `import`
/// lines gathered at the top, and every skipped fence listed with its reason, so an opt-out is
/// read in review rather than taken on trust.
String printSnippets(List<Fence> fences, {required String rewrite}) =>
    printSnippetLibrary(
      fences,
      header: [
        'Printed from the READMEs by tool/readme_snippets.dart. Never edit it: edit the',
        'document, then run',
        '  $rewrite',
        'and the diff is the review.',
      ],
      documents: 'the READMEs',
      className: 'ReadmeSnippets',
    );

/// Prints the Dart library a consumer compiles [fences] as, under the comment lines [header],
/// its snippets in a class named [className], whose documentation says they are the snippets of
/// [documents]: each compiled snippet in a function of its own, its `import` lines gathered at
/// the top, and every skipped fence listed with its reason.
String printSnippetLibrary(
  List<Fence> fences, {
  required List<String> header,
  required String documents,
  required String className,
}) {
  final compiled = [
    for (final fence in fences)
      if (fence.skipped == null) fence,
  ];
  final imports = <String>{
    for (final fence in compiled)
      for (final line in fence.code)
        if (line.trim().startsWith('import ')) line.trim(),
  }.toList()..sort();
  final buffer = StringBuffer();
  for (final line in header) {
    buffer.writeln('// $line');
  }
  buffer
    ..writeln('//')
    ..writeln(
      '// ${compiled.length} snippets compiled, ${fences.length - compiled.length} skipped.',
    );
  for (final fence in fences) {
    if (fence.skipped case final reason?) {
      buffer.writeln('// Skipped, ${fence.document}:${fence.line}: $reason.');
    }
  }
  buffer.writeln('library;');
  if (imports.isNotEmpty) {
    buffer.writeln();
    imports.forEach(buffer.writeln);
  }
  buffer
    ..writeln()
    ..writeln(
      '/// Every Dart snippet of $documents this consumer compiles, each in a function of',
    )
    ..writeln('/// its own, written as a consumer pastes it.')
    ..writeln('abstract final class $className {');
  for (var position = 0; position < compiled.length; position += 1) {
    final fence = compiled[position];
    if (position > 0) buffer.writeln();
    buffer
      ..writeln('  /// ${fence.document}, line ${fence.line}.')
      ..writeln('  static Future<void> snippet${position + 1}() async {');
    final body = fence.code
        .where((line) => !line.trim().startsWith('import '))
        .skipWhile((line) => line.trim().isEmpty);
    for (final line in body) {
      buffer.writeln(line.trim().isEmpty ? '' : '    $line');
    }
    buffer.writeln('  }');
  }
  buffer.writeln('}');
  return buffer.toString();
}
