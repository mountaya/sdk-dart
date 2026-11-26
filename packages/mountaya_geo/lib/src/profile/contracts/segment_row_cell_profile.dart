import 'profile_range.dart';
import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's stretch of the whole itinerary's sparkline, lit in its colour, in
/// a segment table's `profile` column.
final class SegmentRowCellProfile extends SegmentRowCell {
  /// The cell lighting [lit] in [color].
  const SegmentRowCellProfile({required this.lit, required this.color});

  /// The stretch lit.
  final ProfileRange lit;

  /// The colour it is lit in, the leg's, `null` for the table's own.
  final String? color;

  @override
  SegmentTableColumn get column => SegmentTableColumn.profile;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellProfile &&
      other.lit == lit &&
      other.color == color;

  @override
  int get hashCode => Object.hash(column, lit, color);

  @override
  String toString() => 'SegmentRowCellProfile($lit, color: $color)';
}
