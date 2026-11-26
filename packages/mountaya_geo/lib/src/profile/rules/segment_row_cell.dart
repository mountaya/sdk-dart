import '../contracts/altitude_range.dart';
import '../contracts/itinerary_segment_row.dart';
import '../contracts/profile_range.dart';
import '../contracts/segment_row_cell.dart';
import '../contracts/segment_row_cell_altitude.dart';
import '../contracts/segment_row_cell_difficulty.dart';
import '../contracts/segment_row_cell_distance.dart';
import '../contracts/segment_row_cell_duration.dart';
import '../contracts/segment_row_cell_elevation.dart';
import '../contracts/segment_row_cell_profile.dart';
import '../contracts/segment_row_cell_segment.dart';
import '../contracts/segment_table_column.dart';

/// The columns a segment table draws where its caller names none, the
/// `defaultColumns` `geo/profile-segment-table-cells.json` declares: the leg's
/// name, its shape, how far and how much, which is what a roadbook is read
/// for.
const List<SegmentTableColumn> defaultSegmentTableColumns = [
  SegmentTableColumn.segment,
  SegmentTableColumn.profile,
  SegmentTableColumn.distance,
  SegmentTableColumn.elevation,
];

/// What [column] of a segment table states about [row]'s leg
/// (`geo.profile.segment-table-cells`): its name; the whole itinerary's
/// sparkline with its own stretch lit in its colour; its distance over the
/// running distance; its climb and loss over the running climb alone; its
/// altitude band, or the one end known where the other is not, the floor
/// first; its duration; and its difficulty as the itinerary writes it, never
/// translated, since the taxonomy is the itinerary's.
SegmentRowCell segmentRowCell(
  ItinerarySegmentRow row,
  SegmentTableColumn column,
) {
  final metrics = row.metrics;
  return switch (column) {
    SegmentTableColumn.segment => SegmentRowCellSegment(row.name),
    SegmentTableColumn.profile => SegmentRowCellProfile(
      lit: ProfileRange(from: row.from, to: row.to),
      color: row.color,
    ),
    SegmentTableColumn.distance => SegmentRowCellDistance(
      leg: metrics.sectionDistance,
      total: metrics.distance,
    ),
    SegmentTableColumn.elevation => SegmentRowCellElevation(
      ascent: metrics.sectionAscent,
      descent: metrics.sectionDescent,
      totalAscent: metrics.ascent,
    ),
    SegmentTableColumn.altitude => _altitude(
      metrics.altitudeMin,
      metrics.altitudeMax,
    ),
    SegmentTableColumn.duration => SegmentRowCellDuration(metrics.duration),
    SegmentTableColumn.difficulty => SegmentRowCellDifficulty(
      metrics.difficulty,
    ),
  };
}

/// The altitude cell of a band from [min] to [max]: the band where both ends
/// are known, else the one end known, the floor first.
SegmentRowCellAltitude _altitude(double? min, double? max) {
  final lowest = min != null && min.isFinite ? min : null;
  final highest = max != null && max.isFinite ? max : null;
  if (lowest != null && highest != null) {
    return SegmentRowCellAltitude(
      band: AltitudeRange(min: lowest, max: highest),
      single: null,
    );
  }
  return SegmentRowCellAltitude(band: null, single: lowest ?? highest);
}
