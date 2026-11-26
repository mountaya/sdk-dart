import '../../geodesy/rules/geo_equals.dart';
import 'altitude_range.dart';
import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's band where both its ends are known, else the one end known, the
/// floor first, as [single], in a segment table's `altitude` column.
final class SegmentRowCellAltitude extends SegmentRowCell {
  /// The cell stating [band], or [single] where one end is known.
  const SegmentRowCellAltitude({required this.band, required this.single});

  /// The band, where both ends are known.
  final AltitudeRange? band;

  /// The one end known, where the other is not.
  final double? single;

  @override
  SegmentTableColumn get column => SegmentTableColumn.altitude;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellAltitude &&
      other.band == band &&
      geoEquals(other.single, single);

  @override
  int get hashCode => Object.hash(column, band, geoHash(single));

  @override
  String toString() => 'SegmentRowCellAltitude($band, single: $single)';
}
