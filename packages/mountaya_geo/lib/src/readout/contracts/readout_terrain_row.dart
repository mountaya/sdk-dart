part of 'readout_row.dart';

/// The terrain at the point, read off the elevation tiles: its [readings],
/// the altitude, the slope and the aspect, each only where the reading states
/// it.
final class ReadoutTerrainRow extends ReadoutRow {
  /// The row of [readings].
  const ReadoutTerrainRow(this.readings);

  /// The readings, in the order altitude, slope and aspect.
  final List<ReadoutReading> readings;

  @override
  String get row => 'terrain';

  @override
  bool operator ==(Object other) =>
      other is ReadoutTerrainRow && geoEquals(other.readings, readings);

  @override
  int get hashCode => geoHash(readings);

  @override
  String toString() => 'ReadoutTerrainRow($readings)';
}
