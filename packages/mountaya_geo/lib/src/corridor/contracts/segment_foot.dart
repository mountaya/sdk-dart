import 'package:meta/meta.dart';

/// The foot of a point on the last segment `footAround` placed around it: the
/// foot's distance from the point in ground meters, and the fraction of the
/// segment it stands at from the segment's first end, in [0, 1].
///
/// It is written over by each segment a walk places, rather than answered
/// anew, so a walk over every stretch of a long route at each position reads
/// two numbers held unboxed and allocates nothing per stretch: a walk makes
/// one and reads it after each segment, before placing the next. No library
/// publishes it.
@internal
final class SegmentFoot {
  /// The foot of a point on no segment yet, at no distance a walk would keep.
  SegmentFoot();

  /// The foot's distance from the point, in ground meters.
  double distance = double.infinity;

  /// The fraction of the segment the foot stands at from its first end, in
  /// [0, 1].
  double fraction = 0;

  @override
  String toString() => 'SegmentFoot(distance: $distance, fraction: $fraction)';
}
