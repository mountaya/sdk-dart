import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_field.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The place's fields, each written by its declared format, in a waypoint
/// table's `properties` column.
final class WaypointRowCellProperties extends WaypointRowCell {
  /// The cell stating [fields].
  const WaypointRowCellProperties(this.fields);

  /// The place's properties, each with its label and its value as written.
  final List<WaypointField> fields;

  @override
  WaypointTableColumn get column => WaypointTableColumn.properties;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellProperties && geoEquals(other.fields, fields);

  @override
  int get hashCode => Object.hash(column, geoHash(fields));

  @override
  String toString() => 'WaypointRowCellProperties($fields)';
}
