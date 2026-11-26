/// One place in the tree that breaks a law.
final class Finding implements Comparable<Finding> {
  /// A finding at [path], relative to the repository's root, and [line] where it has one.
  const Finding(this.path, this.message, {this.line});

  /// The file or directory, relative to the repository's root, in POSIX form.
  final String path;

  /// The line, counted from 1, or `null` where the finding is about a whole file.
  final int? line;

  /// What is wrong and, where it is not obvious, what stands instead.
  final String message;

  @override
  int compareTo(Finding other) {
    final byPath = path.compareTo(other.path);
    if (byPath != 0) return byPath;
    final byLine = (line ?? 0).compareTo(other.line ?? 0);
    if (byLine != 0) return byLine;
    return message.compareTo(other.message);
  }

  @override
  bool operator ==(Object other) =>
      other is Finding &&
      other.path == path &&
      other.line == line &&
      other.message == message;

  @override
  int get hashCode => Object.hash(path, line, message);

  @override
  String toString() =>
      line == null ? '$path: $message' : '$path:$line: $message';
}

/// What one gate checked and what it found.
final class GateReport {
  /// A report of [gate], which checked what [checked] says.
  GateReport({
    required this.gate,
    required this.checked,
    List<Finding> findings = const [],
    this.notes = const [],
  }) : findings = [...findings]..sort();

  /// The gate's name, as its task is named: `lint:naming`.
  final String gate;

  /// One line saying what the gate read: "412 names checked, 2 exempt".
  final String checked;

  /// Every finding, sorted by path and line.
  final List<Finding> findings;

  /// What a reader should know that is not a failure, such as an exemption and its sentence.
  final List<String> notes;

  /// Whether nothing breaks the law.
  bool get passes => findings.isEmpty;

  /// The report as the gate prints it.
  String get text {
    final buffer = StringBuffer()..writeln('$gate: $checked');
    for (final note in notes) {
      buffer.writeln('  · $note');
    }
    for (final finding in findings) {
      buffer.writeln('  ✗ $finding');
    }
    buffer.writeln(
      passes
          ? '✓ $gate passes.'
          : '✗ $gate fails: ${findings.length} '
                '${findings.length == 1 ? 'finding' : 'findings'}.',
    );
    return buffer.toString();
  }
}
