import '../../geodesy/rules/geo_equals.dart';
import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's own length over the running distance at its end, in a segment
/// table's `distance` column.
final class SegmentRowCellDistance extends SegmentRowCell {
  /// The cell stating [leg] over [total].
  const SegmentRowCellDistance({required this.leg, required this.total});

  /// The leg's own length, in meters.
  final double? leg;

  /// The running distance at its end, in meters.
  final double? total;

  @override
  SegmentTableColumn get column => SegmentTableColumn.distance;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellDistance &&
      geoEquals(other.leg, leg) &&
      geoEquals(other.total, total);

  @override
  int get hashCode => Object.hash(column, geoHash(leg), geoHash(total));

  @override
  String toString() => 'SegmentRowCellDistance($leg, total: $total)';
}
