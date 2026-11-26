import '../../units/contracts/slope_unit.dart';
import '../../units/rules/convert_slope.dart';
import '../contracts/itinerary_segment_row_metrics.dart';

/// A leg's average grade, in degrees (`geo.profile.section-chips`): its climb
/// less its loss, over its length, as [metrics] state them.
///
/// The average rather than the steepest meter, since a chip a few characters
/// wide is read as how hard a leg is; the itinerary's steepest is the stat
/// strip's. `null` where a figure is missing or the leg has no length.
double? sectionGrade(ItinerarySegmentRowMetrics metrics) {
  final distance = metrics.sectionDistance;
  final ascent = metrics.sectionAscent;
  final descent = metrics.sectionDescent;
  if (distance == null || ascent == null || descent == null) return null;
  if (!(distance > 0)) return null;
  return convertSlope(
    (ascent - descent) / distance,
    SlopeUnit.ratio,
    SlopeUnit.degrees,
  );
}
