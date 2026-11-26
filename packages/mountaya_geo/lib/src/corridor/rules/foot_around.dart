import '../../longitude/rules/longitude_delta.dart';
import '../contracts/segment_foot.dart';
import 'meters_per_degree_mean_sphere.dart';
import 'planar_foot.dart';

/// Writes into [foot] the foot of the point at ([pointLongitude],
/// [pointLatitude]) on the segment from ([fromLongitude], [fromLatitude]) to
/// ([toLongitude], [toLatitude]), every coordinate in degrees, the segment
/// placed in the local plane around the point as a corridor places every
/// segment it measures: the foot's distance from the point in ground meters,
/// and the fraction of the segment it stands at from its first end, in [0, 1].
///
/// The plane's degree of latitude is the mean sphere's, and its degree of
/// longitude [metersPerDegreeLongitude], `metersPerDegreeLongitudeAt` the
/// point's latitude, handed in so a walk over many segments reads the cosine
/// once. A longitude is read as an angle, and the segment is kept in one
/// piece: its first end is placed the short way round from the point and its
/// second the short way round from the first. Where the segment runs past the
/// meridian half a turn from the point, the stretch beyond it is nearer the
/// point written a whole turn that way, and the foot there is the one written
/// where it is the nearer, the direct one where the two are as near.
///
/// It is the one placement of a segment that `metersToRoute` measures and a
/// traveller's progress stands on, so a traveller is off a route by the
/// distance their progress is read at. It takes each coordinate as a number
/// and writes into a foot the caller holds, so a walk over coordinates held
/// unboxed allocates nothing per segment. Every position names a place here:
/// a caller skips a vertex that names none, as every walk of a line does.
void footAround(
  SegmentFoot foot,
  double pointLongitude,
  double pointLatitude,
  double metersPerDegreeLongitude,
  double fromLongitude,
  double fromLatitude,
  double toLongitude,
  double toLatitude,
) {
  // Both ends the short way round from the point, then the second moved by
  // the whole turn that brings it within half a turn of the first.
  final startDegrees = longitudeDelta(pointLongitude, fromLongitude);
  final shortDegrees = longitudeDelta(pointLongitude, toLongitude);
  final step = shortDegrees - startDegrees;
  final endDegrees = step.abs() <= 180
      ? shortDegrees
      : shortDegrees - step.sign * 360;

  final startX = startDegrees * metersPerDegreeLongitude;
  final startY = (fromLatitude - pointLatitude) * metersPerDegreeMeanSphere;
  final endX = endDegrees * metersPerDegreeLongitude;
  final endY = (toLatitude - pointLatitude) * metersPerDegreeMeanSphere;
  var fraction = planarFootFraction(0, 0, startX, startY, endX, endY);
  var distance = planarFootDistance(0, 0, startX, startY, endX, endY, fraction);

  // The segment runs past the meridian half a turn from the point: the
  // stretch beyond it is nearer the point written a whole turn that way.
  if (endDegrees.abs() > 180) {
    final turnedX = endDegrees.sign * 360 * metersPerDegreeLongitude;
    final turnedFraction = planarFootFraction(
      turnedX,
      0,
      startX,
      startY,
      endX,
      endY,
    );
    final turnedDistance = planarFootDistance(
      turnedX,
      0,
      startX,
      startY,
      endX,
      endY,
      turnedFraction,
    );
    if (turnedDistance < distance) {
      fraction = turnedFraction;
      distance = turnedDistance;
    }
  }
  foot
    ..distance = distance
    ..fraction = fraction;
}
