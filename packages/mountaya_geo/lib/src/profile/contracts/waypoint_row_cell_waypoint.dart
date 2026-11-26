import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The glyph the place is marked with, its own where the table's set draws it
/// and `waypointFallbackGlyph` otherwise, and its name, `null` for a place
/// with none, which is listed under the `profile` word `unlabelledWaypoint`.
final class WaypointRowCellWaypoint extends WaypointRowCell {
  /// The cell marking the place with [glyph], named [name].
  const WaypointRowCellWaypoint({required this.glyph, required this.name});

  /// The glyph's name.
  final String glyph;

  /// The place's name, `null` where it has none.
  final String? name;

  @override
  WaypointTableColumn get column => WaypointTableColumn.waypoint;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellWaypoint &&
      other.glyph == glyph &&
      other.name == name;

  @override
  int get hashCode => Object.hash(column, glyph, name);

  @override
  String toString() => 'WaypointRowCellWaypoint($glyph, name: $name)';
}
