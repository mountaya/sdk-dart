import '../contracts/elevation_point.dart';
import 'profile_totals.dart';

/// The meters climbed and the meters dropped from an itinerary's start to each
/// sample of its series, index for index with the series' points.
final class CumulativeElevation {
  /// The readings [ascent] and [descent].
  const CumulativeElevation(this.ascent, this.descent);

  /// The meters climbed from the start to each sample.
  final List<double> ascent;

  /// The meters dropped from the start to each sample.
  final List<double> descent;
}

/// The [elevationNoiseThresholdMeters] hysteresis run once over [points] and
/// recorded at every sample.
///
/// A reference altitude is carried forward: a sample at least the threshold
/// above it counts the rise and becomes the reference, one at least the
/// threshold below counts the fall, and any other leaves both, so a jitter of
/// a few meters is never counted. Every figure of a stretch is a difference of
/// these readings, never the hysteresis run over the stretch alone, which
/// would reset the reference at each boundary and clip the threshold off each
/// end: the stretches of an itinerary then sum to its totals exactly.
CumulativeElevation cumulativeElevation(List<ElevationPoint> points) {
  final ascent = <double>[];
  final descent = <double>[];
  if (points.isEmpty) return CumulativeElevation(ascent, descent);
  var climbed = 0.0;
  var dropped = 0.0;
  var reference = points.first.elevation;
  for (final point in points) {
    final delta = point.elevation - reference;
    if (delta >= elevationNoiseThresholdMeters) {
      climbed += delta;
      reference = point.elevation;
    } else if (delta <= -elevationNoiseThresholdMeters) {
      dropped -= delta;
      reference = point.elevation;
    }
    ascent.add(climbed);
    descent.add(dropped);
  }
  return CumulativeElevation(ascent, descent);
}
