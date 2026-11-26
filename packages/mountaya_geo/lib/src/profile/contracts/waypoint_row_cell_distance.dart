import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The running distance to the place, in a waypoint table's `distance`
/// column.
final class WaypointRowCellDistance extends WaypointRowCell {
  /// The cell stating [total].
  const WaypointRowCellDistance(this.total);

  /// The meters from the start of the itinerary.
  final double total;

  @override
  WaypointTableColumn get column => WaypointTableColumn.distance;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellDistance && geoEquals(other.total, total);

  @override
  int get hashCode => Object.hash(column, geoHash(total));

  @override
  String toString() => 'WaypointRowCellDistance($total)';
}
