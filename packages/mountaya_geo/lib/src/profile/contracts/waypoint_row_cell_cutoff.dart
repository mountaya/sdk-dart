import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The place's cut-off as the caller's formatter writes it, `null` with no
/// formatter or no cut-off, in a waypoint table's `cutoff` column.
final class WaypointRowCellCutoff extends WaypointRowCell {
  /// The cell stating [moment].
  const WaypointRowCellCutoff(this.moment);

  /// The cut-off as written.
  final String? moment;

  @override
  WaypointTableColumn get column => WaypointTableColumn.cutoff;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellCutoff && other.moment == moment;

  @override
  int get hashCode => Object.hash(column, moment);

  @override
  String toString() => 'WaypointRowCellCutoff($moment)';
}
