import '../../geodesy/rules/geo_equals.dart';
import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's climb and loss over the running climb at its end, the climb
/// alone, in a segment table's `elevation` column.
final class SegmentRowCellElevation extends SegmentRowCell {
  /// The cell stating [ascent] and [descent] over [totalAscent].
  const SegmentRowCellElevation({
    required this.ascent,
    required this.descent,
    required this.totalAscent,
  });

  /// The meters the leg climbs.
  final double? ascent;

  /// The meters the leg loses, stated positive.
  final double? descent;

  /// The running climb at its end.
  final double? totalAscent;

  @override
  SegmentTableColumn get column => SegmentTableColumn.elevation;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellElevation &&
      geoEquals(other.ascent, ascent) &&
      geoEquals(other.descent, descent) &&
      geoEquals(other.totalAscent, totalAscent);

  @override
  int get hashCode => Object.hash(
    column,
    geoHash(ascent),
    geoHash(descent),
    geoHash(totalAscent),
  );

  @override
  String toString() =>
      'SegmentRowCellElevation($ascent, descent: $descent, totalAscent: $totalAscent)';
}
