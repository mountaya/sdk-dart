/// The changelog as the release writes it (SPEC.md section 10): the notes under `[Unreleased]`
/// moved to a section of [version] dated [date], an empty `[Unreleased]` left above it.
///
/// A changelog that already holds a section of [version] is returned as it is.
String releasedChangelog(String changelog, String version, String date) {
  final lines = changelog.split('\n');
  if (lines.any((line) => line.startsWith('## [$version]'))) return changelog;
  final start = lines.indexWhere(
    (line) => line.trimRight() == '## [Unreleased]',
  );
  if (start < 0) return changelog;
  var end = lines.indexWhere((line) => line.startsWith('## ['), start + 1);
  if (end < 0) end = lines.length;
  final notes = lines.sublist(start + 1, end);
  while (notes.isNotEmpty && notes.first.trim().isEmpty) {
    notes.removeAt(0);
  }
  while (notes.isNotEmpty && notes.last.trim().isEmpty) {
    notes.removeLast();
  }
  return [
    ...lines.sublist(0, start + 1),
    '',
    '## [$version] - $date',
    '',
    ...notes,
    if (end < lines.length) ...['', ...lines.sublist(end)] else '',
  ].join('\n');
}
