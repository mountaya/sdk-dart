part of 'readout_row.dart';

/// The note below the detail zoom that zooming in shows more, under the word
/// [word].
final class ReadoutZoomInRow extends ReadoutRow {
  /// The note under the word [word], `readout.zoomInForDetails` unless
  /// another is named.
  const ReadoutZoomInRow({this.word = 'readout.zoomInForDetails'});

  /// `readout.zoomInForDetails`.
  final String word;

  @override
  String get row => 'zoom-in';

  @override
  bool operator ==(Object other) =>
      other is ReadoutZoomInRow && other.word == word;

  @override
  int get hashCode => word.hashCode;

  @override
  String toString() => 'ReadoutZoomInRow(word: $word)';
}
