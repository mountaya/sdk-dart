import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The place's altitude, in a waypoint table's `altitude` column.
final class WaypointRowCellAltitude extends WaypointRowCell {
  /// The cell stating [altitude].
  const WaypointRowCellAltitude(this.altitude);

  /// The altitude, in meters above sea level, `null` where none reads.
  final double? altitude;

  @override
  WaypointTableColumn get column => WaypointTableColumn.altitude;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellAltitude && geoEquals(other.altitude, altitude);

  @override
  int get hashCode => Object.hash(column, geoHash(altitude));

  @override
  String toString() => 'WaypointRowCellAltitude($altitude)';
}
