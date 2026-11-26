part of 'readout_row.dart';

/// The band the classic overlay draws at the point: the [overlay]'s name, the
/// [measure] its [values] are written in, at the travel-rate form [pace]
/// where the table pins one, the path of the [word] two values stand under,
/// and the moment the map shows, [time].
final class ReadoutBandRow extends ReadoutRow {
  /// The row given.
  const ReadoutBandRow({
    required this.overlay,
    required this.measure,
    required this.pace,
    required this.values,
    required this.word,
    required this.time,
  });

  /// The overlay's name in the reader's language.
  final String overlay;

  /// The measure the values are written in.
  final ReadoutMeasure measure;

  /// The travel-rate form a speed is written at whatever the reader's, or
  /// `null` for the reader's.
  final rest_schema.UnitPace? pace;

  /// The band's bounds in the measure's unit: the two where they differ, the
  /// lower first, else the one.
  final List<double> values;

  /// `readout.overlayRange`, under which two values stand, or `null` for one.
  final String? word;

  /// The moment the map shows, under `readout.overlayTime`, or `null` where
  /// it shows none.
  final ReadoutInstantRow? time;

  @override
  String get row => 'band';

  @override
  bool operator ==(Object other) =>
      other is ReadoutBandRow &&
      other.overlay == overlay &&
      other.measure == measure &&
      other.pace == pace &&
      geoEquals(other.values, values) &&
      other.word == word &&
      other.time == time;

  @override
  int get hashCode =>
      Object.hash(overlay, measure, pace, geoHash(values), word, time);

  @override
  String toString() =>
      'ReadoutBandRow(overlay: $overlay, measure: $measure, pace: $pace, '
      'values: $values, word: $word, time: $time)';
}
