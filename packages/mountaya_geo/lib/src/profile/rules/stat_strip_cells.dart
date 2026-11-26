import '../contracts/resolved_characteristics.dart';
import '../contracts/stat_strip_cell.dart';
import '../contracts/stat_strip_cursor.dart';
import '../contracts/stat_strip_stat.dart';

/// What the stat strip states where its caller names nothing, the
/// `defaultStats` `geo/profile-stat-strip.json` declares: the itinerary's
/// length, its climb, its loss and its highest point.
///
/// The steepest grade, read beside three totals, would read as an average, and
/// no geometry implies a duration or a difficulty.
const List<StatStripStat> defaultStatStripStats = [
  StatStripStat.distance,
  StatStripStat.ascent,
  StatStripStat.descent,
  StatStripStat.elevation,
];

/// What the stat strip over a profile states, in the order [stats] asks
/// (`geo.profile.stat-strip`): the itinerary's length, its duration, its
/// climb and its loss, its highest altitude, its steepest grade and its
/// hardest difficulty, as [characteristics] states them.
///
/// While a scrub stands, [cursor], the distance, the altitude and the grade
/// are the cursor's own, never the itinerary's in their place, so a cursor
/// where no grade reads states no grade. A figure with no value takes no cell,
/// so an itinerary with no elevation states no climb rather than a climb of
/// zero.
List<StatStripCell> statStripCells(
  ResolvedCharacteristics characteristics,
  StatStripCursor? cursor, {
  List<StatStripStat> stats = defaultStatStripStats,
}) => [for (final stat in stats) ?_cell(stat, characteristics, cursor)];

/// The cell of [stat], or `null` where it has no value.
StatStripCell? _cell(
  StatStripStat stat,
  ResolvedCharacteristics characteristics,
  StatStripCursor? cursor,
) {
  if (stat == StatStripStat.difficulty) {
    final difficulty = characteristics.trailDifficultyMax;
    return difficulty == null ? null : StatStripCell.difficulty(difficulty);
  }
  final number = switch (stat) {
    StatStripStat.distance => cursor?.distance ?? characteristics.distance,
    StatStripStat.duration => characteristics.duration,
    StatStripStat.ascent => characteristics.ascent,
    StatStripStat.descent => characteristics.descent,
    StatStripStat.elevation => cursor?.elevation ?? characteristics.altitudeMax,
    StatStripStat.grade =>
      cursor == null ? characteristics.slopeMax : cursor.grade,
    StatStripStat.difficulty => null,
  };
  return number == null
      ? null
      : StatStripCell.figure(stat: stat, number: number);
}
