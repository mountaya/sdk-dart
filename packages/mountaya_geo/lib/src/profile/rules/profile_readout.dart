import '../contracts/elevation_point.dart';
import '../contracts/elevation_series.dart';
import '../contracts/profile_class.dart';
import '../contracts/profile_readout.dart';
import '../contracts/readout_cell.dart';
import '../contracts/readout_stat.dart';
import 'grade_at.dart';
import 'range_totals.dart';
import 'stretch_at.dart';

/// What a cursor readout states where its caller names nothing, the
/// `defaultStats` `geo/profile-cursor-readout.json` declares: where the cursor
/// stands, then what it took to get there.
const List<ReadoutStat> defaultReadoutStats = [
  ReadoutStat.distance,
  ReadoutStat.elevation,
  ReadoutStat.ascent,
  ReadoutStat.descent,
];

/// What a profile states about [point], the sample of [series] its cursor
/// stands on, in the order [stats] asks (`geo.profile.cursor-readout`).
///
/// The sample's own distance and altitude, never a point read between two
/// samples; the ascent and the descent from the itinerary's start, read off
/// the one cumulative scan of the whole series (`rangeTotals`), so the figure
/// and the last row of a table beside it are one number; the grade across the
/// window centred on it (`gradeAt`); and the stretch of [stretches] its
/// distance reads (`stretchAt`), the later of two at a meter they share. A
/// figure with no value is left out.
ProfileReadout profileReadout(
  ElevationSeries series,
  ElevationPoint point, {
  List<ReadoutStat> stats = defaultReadoutStats,
  List<ProfileClass> stretches = const [],
}) {
  final climbs =
      stats.contains(ReadoutStat.ascent) || stats.contains(ReadoutStat.descent);
  final reached = climbs ? rangeTotals(series, 0, point.distance) : null;
  final cells = <ReadoutCell>[
    for (final stat in stats)
      if (switch (stat) {
            ReadoutStat.distance => point.distance,
            ReadoutStat.elevation => point.elevation,
            ReadoutStat.ascent => reached?.ascent,
            ReadoutStat.descent => reached?.descent,
          }
          case final value?)
        ReadoutCell(stat: stat, value: value),
  ];
  return ProfileReadout(
    cells: cells,
    grade: gradeAt(series.points, point.distance),
    stretch: stretchAt(stretches, point.distance),
  );
}
