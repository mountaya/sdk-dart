import '../../geodesy/rules/geo_equals.dart';
import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The seconds the leg is expected to take, in a segment table's `duration`
/// column.
final class SegmentRowCellDuration extends SegmentRowCell {
  /// The cell stating [seconds].
  const SegmentRowCellDuration(this.seconds);

  /// The time the leg is expected to take, in seconds, or `null` where it states none.
  final double? seconds;

  @override
  SegmentTableColumn get column => SegmentTableColumn.duration;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellDuration && geoEquals(other.seconds, seconds);

  @override
  int get hashCode => Object.hash(column, geoHash(seconds));

  @override
  String toString() => 'SegmentRowCellDuration($seconds)';
}
