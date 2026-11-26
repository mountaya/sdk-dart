import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's name, in a segment table's `segment` column.
final class SegmentRowCellSegment extends SegmentRowCell {
  /// The cell naming its leg [name].
  const SegmentRowCellSegment(this.name);

  /// The leg's name.
  final String name;

  @override
  SegmentTableColumn get column => SegmentTableColumn.segment;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellSegment && other.name == name;

  @override
  int get hashCode => Object.hash(column, name);

  @override
  String toString() => 'SegmentRowCellSegment($name)';
}
