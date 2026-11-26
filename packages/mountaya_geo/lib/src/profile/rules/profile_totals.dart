import '../contracts/elevation_series.dart';
import '../contracts/profile_totals.dart';
import 'cumulative_elevation.dart';
import 'steepest_grade.dart';

/// The rise or fall a stretch must reach before it counts as ascent or
/// descent, the `elevationNoiseThresholdMeters` `geo/elevation-totals.json`
/// declares.
///
/// A sample this far above or below the last one counted is counted, and any
/// nearer is noise. Summed straight from sampled terrain, a flat road reports
/// hundreds of meters of climb.
const double elevationNoiseThresholdMeters = 5;

/// The run a maximum grade is measured over, the `gradeWindowMeters`
/// `geo/elevation-totals.json` declares, so the figure means the steepest
/// hundred meters rather than the ratio of two noisy altitudes a few meters
/// apart.
const double gradeWindowMeters = 100;

/// An itinerary's figures derived from its [series] (`geo.profile.totals`):
/// its length, the whole series' total distance; its ascent and descent,
/// accumulated through the [elevationNoiseThresholdMeters] hysteresis; its
/// altitude band, the series' own; and its steepest ascending
/// [gradeWindowMeters], in degrees and never under 0.
///
/// Treat the ascent and the descent as estimates: the hysteresis removes the
/// double counting raw terrain samples produce and clips up to the threshold
/// off each genuine climb, so an itinerary holding its server's metrics states
/// those. A series with no sample states its length alone.
ProfileTotals profileTotals(ElevationSeries series) {
  final points = series.points;
  if (points.isEmpty) {
    return ProfileTotals(
      distance: series.totalDistance,
      ascent: null,
      descent: null,
      elevationMin: null,
      elevationMax: null,
      gradeMax: null,
    );
  }
  final cumulative = cumulativeElevation(points);
  return ProfileTotals(
    distance: series.totalDistance,
    ascent: cumulative.ascent.last,
    descent: cumulative.descent.last,
    elevationMin: series.minElevation,
    elevationMax: series.maxElevation,
    gradeMax: steepestGrade(points, double.negativeInfinity, double.infinity),
  );
}
