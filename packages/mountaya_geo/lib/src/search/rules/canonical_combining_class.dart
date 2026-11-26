import 'canonical_combining_class_table.dart';

/// The canonical combining class of [codePoint] in the Unicode version the
/// search's fold pins (`unicodeDataVersion`): 0 for a starter, and the class
/// that orders a combining mark among the marks beside it otherwise.
///
/// A code point the version does not assign, or one that is no code point,
/// is a starter.
int canonicalCombiningClass(int codePoint) => _classes[codePoint] ?? 0;

/// [canonicalCombiningClassTable], read once on first use.
final Map<int, int> _classes = _readClasses();

Map<int, int> _readClasses() {
  final classes = <int, int>{};
  for (final entry in canonicalCombiningClassTable.split(' ')) {
    final colon = entry.indexOf(':');
    final range = entry.substring(0, colon);
    final value = int.parse(entry.substring(colon + 1));
    final dash = range.indexOf('-');
    final first = int.parse(
      dash < 0 ? range : range.substring(0, dash),
      radix: 16,
    );
    final last = dash < 0
        ? first
        : int.parse(range.substring(dash + 1), radix: 16);
    for (var codePoint = first; codePoint <= last; codePoint += 1) {
      classes[codePoint] = value;
    }
  }
  return classes;
}
