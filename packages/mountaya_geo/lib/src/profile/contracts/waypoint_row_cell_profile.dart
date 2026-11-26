import 'profile_range.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The stretch reaching the place, lit on the whole itinerary's sparkline, in
/// a waypoint table's `profile` column.
final class WaypointRowCellProfile extends WaypointRowCell {
  /// The cell lighting [lit].
  const WaypointRowCellProfile(this.lit);

  /// The stretch lit.
  final ProfileRange lit;

  @override
  WaypointTableColumn get column => WaypointTableColumn.profile;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellProfile && other.lit == lit;

  @override
  int get hashCode => Object.hash(column, lit);

  @override
  String toString() => 'WaypointRowCellProfile($lit)';
}
