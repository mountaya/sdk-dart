import 'package:meta/meta.dart';

/// One run of a title the query matched (`geo.search.highlight`), from
/// [start] up to [end], each an index into the title as Dart counts one, in
/// UTF-16 code units, as `String.substring` and a `TextSpan` read it.
///
/// A run always holds whole code points with their combining marks, so it
/// never splits a surrogate pair. Two are equal where they hold the same
/// indexes.
@immutable
final class HighlightRange {
  /// The run from [start] up to, and not including, [end].
  const HighlightRange({required this.start, required this.end});

  /// The index of the run's first code unit.
  final int start;

  /// The index past the run's last code unit.
  final int end;

  @override
  bool operator ==(Object other) =>
      other is HighlightRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'HighlightRange($start, $end)';
}
