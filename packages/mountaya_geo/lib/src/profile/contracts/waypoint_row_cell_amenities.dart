import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_row_cell.dart';
import 'waypoint_table_column.dart';

/// The services the place offers, in the order it states them, in a waypoint
/// table's `amenities` column.
final class WaypointRowCellAmenities extends WaypointRowCell {
  /// The cell stating [amenities].
  const WaypointRowCellAmenities(this.amenities);

  /// The services.
  final List<rest_schema.WaypointAmenity> amenities;

  @override
  WaypointTableColumn get column => WaypointTableColumn.amenities;

  @override
  bool operator ==(Object other) =>
      other is WaypointRowCellAmenities &&
      geoEquals(other.amenities, amenities);

  @override
  int get hashCode => Object.hash(column, geoHash(amenities));

  @override
  String toString() => 'WaypointRowCellAmenities($amenities)';
}
