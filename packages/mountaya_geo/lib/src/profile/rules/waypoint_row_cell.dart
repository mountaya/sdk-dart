import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../data/contracts/waypoint_details_property.dart';
import '../../icons/contracts/glyph_set.dart';
import '../../icons/rules/waypoint_sprite_id.dart';
import '../../units/contracts/unit_preferences.dart';
import '../contracts/itinerary_waypoint_row.dart';
import '../contracts/profile_range.dart';
import '../contracts/waypoint_field.dart';
import '../contracts/waypoint_row_cell.dart';
import '../contracts/waypoint_row_cell_altitude.dart';
import '../contracts/waypoint_row_cell_amenities.dart';
import '../contracts/waypoint_row_cell_cutoff.dart';
import '../contracts/waypoint_row_cell_distance.dart';
import '../contracts/waypoint_row_cell_elevation.dart';
import '../contracts/waypoint_row_cell_profile.dart';
import '../contracts/waypoint_row_cell_properties.dart';
import '../contracts/waypoint_row_cell_waypoint.dart';
import '../contracts/waypoint_table_column.dart';
import 'waypoint_property_link.dart';
import 'waypoint_property_value.dart';

/// The columns a waypoint table draws where its caller names none, the
/// `defaultColumns` `geo/profile-waypoint-table-cells.json` declares: the
/// place, its shape, how far, how much climb, and what is there.
const List<WaypointTableColumn> defaultWaypointTableColumns = [
  WaypointTableColumn.waypoint,
  WaypointTableColumn.profile,
  WaypointTableColumn.distance,
  WaypointTableColumn.elevation,
  WaypointTableColumn.amenities,
];

/// What [column] of a waypoint table states about [row]'s place
/// (`geo.profile.waypoint-table-cells`).
///
/// Its glyph, its own where [glyphs], the set the table marks places with,
/// draws it and `waypointFallbackGlyph` otherwise, and its name; the whole
/// itinerary's sparkline with the stretch reaching it lit; its running
/// distance; the climb and loss since the previous place; its altitude; its
/// services in the order it states them; its cut-off only through
/// [formatCutoffAt], since an instant needs a time zone only the caller
/// holds; and its fields, each written by its declared format for [units]
/// (`waypointPropertyValue`), with the address a link field is anchored by.
WaypointRowCell waypointRowCell(
  ItineraryWaypointRow row,
  WaypointTableColumn column,
  GlyphSet glyphs,
  UnitPreferences units, {
  String Function(DateTime cutoffAt)? formatCutoffAt,
}) {
  final details = row.place.details;
  final metrics = row.metrics;
  switch (column) {
    case WaypointTableColumn.waypoint:
      final own = row.place.glyph;
      final glyph = own != null && glyphs.markup.containsKey(own)
          ? own
          : waypointFallbackGlyph;
      return WaypointRowCellWaypoint(glyph: glyph, name: row.place.name);
    case WaypointTableColumn.profile:
      return WaypointRowCellProfile(ProfileRange(from: row.from, to: row.to));
    case WaypointTableColumn.distance:
      return WaypointRowCellDistance(metrics.distance);
    case WaypointTableColumn.elevation:
      return WaypointRowCellElevation(
        ascent: metrics.sectionAscent,
        descent: metrics.sectionDescent,
      );
    case WaypointTableColumn.altitude:
      return WaypointRowCellAltitude(metrics.altitude);
    case WaypointTableColumn.amenities:
      return WaypointRowCellAmenities(
        details?.amenities ?? const <rest_schema.WaypointAmenity>[],
      );
    case WaypointTableColumn.cutoff:
      final cutoffAt = details?.timing?.cutoffAt;
      return WaypointRowCellCutoff(
        cutoffAt != null && formatCutoffAt != null
            ? formatCutoffAt(cutoffAt)
            : null,
      );
    case WaypointTableColumn.properties:
      return WaypointRowCellProperties([
        for (final property
            in details?.properties ?? const <WaypointDetailsProperty>[])
          WaypointField(
            key: property.key,
            label: property.label,
            value: waypointPropertyValue(
              property,
              units,
              formatInstant: formatCutoffAt,
            ),
            href: waypointPropertyLink(property),
          ),
      ]);
  }
}
