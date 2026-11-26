import 'package:meta/meta.dart';

import 'waypoint_table_column.dart';

/// What one cell of a waypoint row states (`geo.profile.waypoint-table-cells`),
/// as a model before any of it is written: meters, a loss stated positive as
/// the wire states it, and `null` where the row has no figure.
///
/// The family is the eight columns' cells and no other, each in a file of its
/// own; two are equal where they stand in one column stating the same, numbers
/// as the same number and texts as written.
@immutable
abstract base class WaypointRowCell {
  /// The constructor each kind of the family calls.
  const WaypointRowCell();

  /// The column the cell stands in.
  WaypointTableColumn get column;
}
