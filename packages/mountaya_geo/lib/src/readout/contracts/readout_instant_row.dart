part of 'readout_row.dart';

/// The moment the map shows, under the word [word], stated alone for a vector
/// overlay whose band is not stated, and beside a band.
final class ReadoutInstantRow extends ReadoutRow {
  /// The row of [moment].
  const ReadoutInstantRow({
    required this.moment,
    this.word = 'readout.overlayTime',
  });

  /// The moment the map shows (`geo.layers.overlay-instant`).
  final DateTime moment;

  /// `readout.overlayTime`.
  final String word;

  @override
  String get row => 'instant';

  @override
  bool operator ==(Object other) =>
      other is ReadoutInstantRow &&
      other.moment.isAtSameMomentAs(moment) &&
      other.word == word;

  @override
  int get hashCode => Object.hash(moment.millisecondsSinceEpoch, word);

  @override
  String toString() => 'ReadoutInstantRow(moment: $moment, word: $word)';
}
