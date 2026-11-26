import 'package:meta/meta.dart';

/// When a zone of a readout is active (`geo.readout.rows`): its [start], its
/// [end], or both, and the path of the [word] that writes them.
///
/// Two are equal where every member is.
@immutable
final class ReadoutWindow {
  /// The window from [start] to [end], written by [word].
  const ReadoutWindow({this.start, this.end, required this.word});

  /// When the window opens, or `null` where it states no start.
  final DateTime? start;

  /// When the window closes, or `null` where it states no end.
  final DateTime? end;

  /// The path of the template that writes the window:
  /// `readout.zoneWindowRange` for both bounds, `readout.zoneWindowFrom` for
  /// a start alone and `readout.zoneWindowUntil` for an end alone.
  final String word;

  @override
  bool operator ==(Object other) =>
      other is ReadoutWindow &&
      other.start == start &&
      other.end == end &&
      other.word == word;

  @override
  int get hashCode => Object.hash(start, end, word);

  @override
  String toString() => 'ReadoutWindow(start: $start, end: $end, word: $word)';
}
