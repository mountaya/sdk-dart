part of 'readout_row.dart';

/// The point's coordinates: the [text] `geo.format.lnglat` writes, and the
/// pair a copy writes, [copy], under the word [word].
final class ReadoutCoordinatesRow extends ReadoutRow {
  /// The row given.
  const ReadoutCoordinatesRow({
    required this.text,
    required this.copy,
    this.word = 'readout.coordinates',
  });

  /// The point as `formatLngLat` writes it, `45.9237°N 6.8652°E`.
  final String text;

  /// The pair a copy writes: the latitude then the longitude, each to five
  /// places, `45.92370, 6.86520`.
  final String copy;

  /// `readout.coordinates`.
  final String word;

  @override
  String get row => 'coordinates';

  @override
  bool operator ==(Object other) =>
      other is ReadoutCoordinatesRow &&
      other.text == text &&
      other.copy == copy &&
      other.word == word;

  @override
  int get hashCode => Object.hash(text, copy, word);

  @override
  String toString() =>
      'ReadoutCoordinatesRow(text: $text, copy: $copy, word: $word)';
}
