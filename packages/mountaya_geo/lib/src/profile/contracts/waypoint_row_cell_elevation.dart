import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The climb and loss since the previous place, in a waypoint table's
/// `elevation` column.
final class WaypointRowCellElevation extends WaypointRowCell {
  /// The cell stating [ascent] and [descent].
  const WaypointRowCellElevation({required this.ascent, required this.descent});

  /// The meters climbed since the previous place.
  final double? ascent;

  /// The meters lost since the previous place, stated positive.
  final double? descent;

  @override
  WaypointTableColumn get column => WaypointTableColumn.elevation;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellElevation &&
      geoEquals(other.ascent, ascent) &&
      geoEquals(other.descent, descent);

  @override
  int get hashCode => Object.hash(column, geoHash(ascent), geoHash(descent));

  @override
  String toString() => 'WaypointRowCellElevation($ascent, descent: $descent)';
}
